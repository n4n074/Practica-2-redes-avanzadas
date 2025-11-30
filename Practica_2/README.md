GUIA DE ISNTALACION Y EJECUCIÓN PASO A PASO:

DESCRIPCIÓN DE LOS ENTORNOS DE DEV Y PROD:
    DEV:
    En el entorno de desarrollo tenemos los modulos de database, load-balancer, monitoring, storage y web-app, cada modulo trabaja en relacion con otros para realizar el trabajo pedido.
    El modulo de web es principalmente la interfaz del trabajo y que nos permite ver todo el trabajo, la pagina web nos permite interacturar con la base de datos y comprobar el correcto uso de la memoria cache, que se comunican con la base de datos y con la memoria para cargar los datos.
    Prometheus es el encargado de "vigilar" la pagina web y que esta esté bien ademas de que prometheus se pueden hacer peticiones sobre estadisticas del monitoreo, grafana visualiza este monitoreo y se lo muestra al usuario.
    Otro modulo es el MINIO, el minio guarda las fotos de perfil de los usuarios y gracias a que en la base de datos guardamos la URL de cada usuario podemos ver dicha foto por pantalla en la web.
    El load balancer es el encargado de repartir las peticiones entre las dos instancias de la pagina web, en el trabajo sigue una politica de ROUND-ROBIN.

    PROD: 
    En el caso de producción el entorno funciona practicamente igual pero tiene una diferencia y es la existencia de una memoria cache, la memoria cache funciona como back-up o seguro en caso de que la base de datos falle, esta tiene una duracion de 5 min y funciona trabajando con la app web. En el caso de este entorno la memoria cache tiene preferencia, es decir, primero se mira que haya datos en la memoria cache o que esta esté funcionando antes de realizar cualquier peticion a la base de datos, se le da preferencia a la memoria cache ya que es más rapida que la base de datos.

DIAGRAMA DE LA ARQUITECTURA DEL SERVICIO:
┌─────────────────────────────────────────────────────────────┐
│                         ENTORNO DEV                         │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌──────────────┐                                           │
│  │   Cliente    │                                           │
│  │  (Browser)   │                                           │
│  └──────┬───────┘                                           │
│         │ :80                                               │
│         ▼                                                   │
│  ┌─────────────────┐          ┌──────────────┐              │
│  │ Load Balancer   │◄────────►│  Prometheus  │ :9090        │
│  │    (Nginx)      │          │              │              │
│  └────────┬────────┘          └──────────────┘              │
│           │                           ▲                     │
│     ┌─────┴─────┐                     │                     │
│     │           │                     │                     │
│     ▼           ▼                     │                     │
│  ┌────────┐  ┌────────┐       ┌──────┴──────┐               │
│  │Web App │  │Web App │◄─────►│   Grafana   │ :3000         │
│  │   #1   │  │   #2   │       │             │               │
│  └───┬────┘  └───┬────┘       └─────────────┘               │
│      │ :8000     │ :8001                                    │
│      │           │                                          │
│      └─────┬─────┘                                          │
│            │                                                │
│     ┌──────┴──────┬──────────┐                              │
│     ▼             ▼          ▼                              │
│  ┌──────────┐  ┌──────┐  ┌──────┐                           │
│  │PostgreSQL│  │MinIO │  │(Sin  │                           │
│  │  :5432   │  │:9000 │  │Redis)│                           │
│  └──────────┘  └──────┘  └──────┘                           │
│                 :9001                                       │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│                        ENTORNO PROD                             │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌──────────────┐                                               │
│  │   Cliente    │                                               │
│  │  (Browser)   │                                               │
│  └──────┬───────┘                                               │
│         │ :8081                                                 │
│         ▼                                                       │
│  ┌─────────────────┐          ┌──────────────┐                  │
│  │ Load Balancer   │◄────────►│  Prometheus  │ :9091            │
│  │    (Nginx)      │          │              │                  │
│  └────────┬────────┘          └──────────────┘                  │
│           │                           ▲                         │
│     ┌─────┴─────┬─────┐               │                         │
│     │           │     │               │                         │
│     ▼           ▼     ▼               │                         │
│  ┌────────┐  ┌────────┐  ┌────────┐  │                          │
│  │Web App │  │Web App │  │Web App │◄─┼────►┌──────────┐         │
│  │   #1   │  │   #2   │  │   #3   │  │     │ Grafana  │:3001    │
│  └───┬────┘  └───┬────┘  └───┬────┘  │     └──────────┘         │
│      │ :8100     │ :8101     │ :8102 │                          │
│      │           │           │       │                          │
│      └─────┬─────┴─────┬─────┘       │                          │
│            │           │             │                          │
│     ┌──────┴──────┬────┴────┬────────┘                          │
│     ▼             ▼         ▼                                   │
│  ┌──────────┐  ┌──────┐  ┌──────┐                               │
│  │PostgreSQL│  │MinIO │  │Redis │                               │
│  │  :5432   │  │:9002 │  │:6379 │                               │
│  └──────────┘  └──────┘  └──────┘                               │
│                 :9003                                           │
└─────────────────────────────────────────────────────────────────┘


RESULTADOS DE LAS PRUEBAS Y VERIFICACIONES:

    -APP WEB:
    ![alt text](<Captura de pantalla 2025-11-30 170353.png>)
    ![alt text](image.png)
    La app web se ve correctamente en ambos entornos, la primera foto es sin memoria cache (entorno de dev) y la segunda es con memoria cache (entorno de prod)

    -BASE DE DATOS:
    Para la base de datos podemos ver como se puede añadir una persona a nuestra base de datos:
    ![alt text](<Captura de pantalla 2025-11-30 171002.png>)
    Aqui podemos ver el usuario, su correo y una foto que se guarda en MINIO que ya veremos mas adelante
    Lo mismo pero para el entorno de prod:
    ![alt text](image-1.png)

    -MEMORIA CACHE:
    Para la memoria cache lo que hacemos es parar la base de datos en docker desktop y recargamos para ver como los datos siguen ahi pero en este caso desde la memoria cache.
    ![alt text](image-2.png)
    ![alt text](<Captura de pantalla 2025-11-30 171449.png>)
    En el caso de parar la memoria cache si que perderiamos los datos:
    ![alt text](image-3.png)
    ![alt text](image-4.png)
    Pero si levantamos la memoria cache si que tenemos los datos:
    ![alt text](image-6.png)
    ![alt text](image-5.png)

    -MINIO:
    Con los datos que tenemos cargados vamos a abrir los minios de ambos entornos para ver como la foto esta cargada (estan en puertos distintos)
    ![alt text](image-7.png)
    ![alt text](<Captura de pantalla 2025-11-30 171847.png>)

    -PROMETHEUS:
    El prometheus de ambos entornos estan levantados y dicen que las dos instancias de la pagina web de desarrollo y las 3 de produccion estan levantados
    ![alt text](image-8.png)
    ![alt text](image-9.png)
    Estos se comunican por la red interna de docker y tambien podemos hacer peticiones para el monitoreo de la pagina web.

    -GRAFANA:
    Solo he conseguido levantar grafana pero no conectarlo con Prometheus
    ![alt text](image-10.png)
    ![alt text](<Captura de pantalla 2025-11-30 180928.png>)

    -LOAD-BALANCER:
    El load-balancer funciona para ambos entornos, usando la url localhost:80 puedo acceder como maximo a dos intancias
    ![alt text](<Captura de pantalla 2025-11-30 181212.png>)
    ![alt text](image-11.png)

    Para el entorno de prod también podemos tener 3 instancias abiertas:
    ![alt text](image-12.png)

EXPLICACION DEL SCRIPT:
    Mi script tiene varios comando para realizar las comprobaciones, tenemos uno para levantar el entorno de dev, luego el de prod y por ultimo uno para levantar ambos, por ultimo tengo un comando para parar la base de datos y otro para parar la memoria cache, por ultimo también tengo uno para parar todos los contenedores.