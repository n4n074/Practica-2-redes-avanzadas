from flask import Flask, render_template, request, jsonify, redirect, url_for
import os
import psycopg2
from psycopg2.extras import RealDictCursor
import redis
from minio import Minio
import requests
import time
import socket
from werkzeug.utils import secure_filename
import uuid
import json
from prometheus_flask_exporter import PrometheusMetrics

app = Flask(__name__)
app.config['MAX_CONTENT_LENGTH'] = 16 * 1024 * 1024  # 16MB max

metrics = PrometheusMetrics(app)
metrics.info('app_info', 'Application info', version='1.0.0')

# Configuración desde variables de entorno
DB_HOST = os.getenv('DB_HOST')
DB_PORT = int(os.getenv('DB_PORT'))
DB_NAME = os.getenv('DB_NAME')
DB_USER = os.getenv('DB_USER')
DB_PASSWORD = os.getenv('DB_PASSWORD')

REDIS_HOST = os.getenv('REDIS_HOST')
REDIS_PORT = int(os.getenv('REDIS_PORT'))
MINIO_ENDPOINT = os.getenv('MINIO_ENDPOINT')
MINIO_USER = os.getenv('MINIO_USER')
MINIO_PASSWORD = os.getenv('MINIO_PASSWORD')
MINIO_PUBLIC_PORT = os.getenv('MINIO_PUBLIC_PORT')

LB_HOST = os.getenv('LB_HOST', 'dev-load-balancer')
LB_PORT = int(os.getenv('LB_PORT', '80'))

INSTANCE_ID = socket.gethostname()
BUCKET_NAME = "user-images"
CACHE_TTL = 300  
USERS_CACHE_KEY = "users_list"

ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif'}


def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

def get_db():
    return psycopg2.connect(
        host=DB_HOST,
        port=DB_PORT,
        database=DB_NAME,
        user=DB_USER,
        password=DB_PASSWORD
    )

def get_redis():
    return redis.Redis(host=REDIS_HOST, port=REDIS_PORT, decode_responses=True)

def get_minio():
    return Minio(
        MINIO_ENDPOINT,
        access_key=MINIO_USER,
        secret_key=MINIO_PASSWORD,
        secure=False
    )

def invalidate_users_cache():
    """Invalida la caché de usuarios"""
    try:
        r = get_redis()
        r.delete(USERS_CACHE_KEY)
    except:
        pass

def get_users_from_cache():
    """Obtiene usuarios desde caché Redis"""
    try:
        r = get_redis()
        cached_data = r.get(USERS_CACHE_KEY)
        if cached_data:
            return json.loads(cached_data), True  # True = desde caché
    except:
        pass
    return None, False

def save_users_to_cache(users_list):
    """Guarda usuarios en caché Redis"""
    try:
        r = get_redis()
        r.setex(USERS_CACHE_KEY, CACHE_TTL, json.dumps(users_list))
    except:
        pass

def check_postgres():
    try:
        conn = get_db()
        conn.close()
        return True
    except:
        return False

def check_redis():
    try:
        r = get_redis()
        r.ping()
        return True
    except:
        return False

def check_minio():
    try:
        client = get_minio()
        client.list_buckets()
        return True
    except:
        return False

def check_load_balancer():
    try:
        response = requests.get(f'http://{LB_HOST}:{LB_PORT}/health', timeout=3)
        return response.status_code == 200
    except:
        return False

@app.route('/')
def index():
    return render_template(
        'index.html',
        db_status=check_postgres(),
        cache_status=check_redis(),
        minio_status=check_minio(),
        lb_status=check_load_balancer(),
        instance_id=INSTANCE_ID
    )

@app.route('/users')
def users():
    from_cache = False
    query_time = 0
    
    try:
        start_time = time.time()
        
        # Intentar obtener desde caché
        users_list, from_cache = get_users_from_cache()
        
        if users_list is None:
            # Si no está en caché, consultar base de datos
            conn = get_db()
            cur = conn.cursor(cursor_factory=RealDictCursor)
            cur.execute("SELECT * FROM users ORDER BY created_at DESC")
            users_list = cur.fetchall()
            cur.close()
            conn.close()
            
            # Convertir a lista de diccionarios normales para JSON
            users_list = [dict(user) for user in users_list]
            
            # Convertir datetime a string para poder serializar en JSON
            for user in users_list:
                if user.get('created_at'):
                    user['created_at'] = user['created_at'].isoformat()
            
            # Guardar en caché
            save_users_to_cache(users_list)
        
        query_time = round((time.time() - start_time) * 1000, 2)
        
        # Generar URL completa para cada imagen
        for user in users_list:
            if user.get('image_url'):
                user['image_display_url'] = f"http://localhost:{MINIO_PUBLIC_PORT}/{BUCKET_NAME}/{user['image_url']}"
            else:
                user['image_display_url'] = None
        
        return render_template(
            'users.html', 
            users = users_list, 
            instance_id = INSTANCE_ID,
            from_cache = from_cache,
            query_time = query_time
        )
    except Exception as e:
        return render_template(
            'users.html', 
            users = [], 
            error = str(e), 
            instance_id = INSTANCE_ID,
            from_cache = False,
            query_time = 0
        )

@app.route('/users/add', methods=['POST'])
def add_user():
    name = request.form.get('name')
    email = request.form.get('email')
    image = request.files.get('image')
    
    image_url = None
    
    try:
        # Subir imagen a MinIO si existe
        if image and allowed_file(image.filename):
            filename = secure_filename(image.filename)
            unique_filename = f"{uuid.uuid4()}_{filename}"
            
            client = get_minio()
            client.put_object(
                BUCKET_NAME,
                unique_filename,
                image,
                length = -1,
                part_size = 10*1024*1024,
                content_type = image.content_type
            )
            
            image_url = unique_filename
        
        # Guardar en base de datos
        conn = get_db()
        cur = conn.cursor()
        cur.execute(
            "INSERT INTO users (name, email, image_url) VALUES (%s, %s, %s)",
            (name, email, image_url)
        )
        conn.commit()
        cur.close()
        conn.close()
        
        # Invalidar caché para que se recargue con el nuevo usuario
        invalidate_users_cache()
        
    except Exception as e:
        print(f"Error: {e}")
    
    return redirect(url_for('users'))

@app.route('/users/delete/<int:user_id>')
def delete_user(user_id):
    try:
        conn = get_db()
        cur = conn.cursor(cursor_factory=RealDictCursor)
        
        # Obtener la imagen antes de eliminar
        cur.execute("SELECT image_url FROM users WHERE id = %s", (user_id,))
        user = cur.fetchone()
        
        if user and user['image_url']:
            # Eliminar imagen de MinIO
            client = get_minio()
            try:
                client.remove_object(BUCKET_NAME, user['image_url'])
            except:
                pass
        
        # Eliminar usuario
        cur.execute("DELETE FROM users WHERE id = %s", (user_id,))
        conn.commit()
        cur.close()
        conn.close()
        
        # Invalidar caché
        invalidate_users_cache()
        
    except Exception as e:
        print(f"Error: {e}")
    
    return redirect(url_for('users'))


if __name__ == '__main__':
    app.run(host='0.0.0.0', port=80)