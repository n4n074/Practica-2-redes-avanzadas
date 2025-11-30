#!/bin/bash

echo "1) Levantar DEV"
echo "2) Levantar PROD"
echo "3) Parar bases de datos (dev y prod)"
echo "4) Parar cache (Redis de prod)"
echo "5) Levantar ambos entornos"
echo "6) Parar todo"
echo "7) Ver estado"
echo ""
read -p "Opción: " option

case $option in
    1)
        cd /home/joan/Practica_2/environment/dev
        terraform apply -auto-approve
        ;;
    2)
        cd /home/joan/Practica_2/environment/prod
        terraform apply -auto-approve
        ;;
    3)
        docker stop dev-postgres prod-postgres
        ;;
    4)
        docker stop prod-redis
        ;;
    5)
        cd /home/joan/Practica_2/environment/dev
        terraform apply -auto-approve
        cd /home/joan/Practica_2/environment/prod
        terraform apply -auto-approve
        ;;
    6)
        docker stop $(docker ps -q --filter "name=dev-") $(docker ps -q --filter "name=prod-")
        ;;
    7)
        docker ps --format "table {{.Names}}\t{{.Status}}" | grep -E "dev-|prod-|NAMES"
        ;;
    *)
        echo "Opción inválida"
        ;;
esac