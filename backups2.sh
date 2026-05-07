#!/bin/bash

set -e
source .env
touch logs.txt

BACKUP_DIR="$HOME/backups"
DATE=$(date +%Y-%m-%d_%H-%M-%S)

echo "Creando carpeta backups"
mkdir -p "$BACKUP_DIR"
echo "$(date) - Carpeta lista" >> logs.txt


if mysql -u "$DB_USER" -p"$DB_PASSWORD" -e "USE $DB_NAME"
then
    echo "Conexion a mariadb correcta"
    echo "$(date) - Conexion exitosa" >> logs.txt
else
    echo "Upss fallo la conexion a mariaDB"
    echo "$(date) - Error de conexion" >> logs.txt
    exit 1
fi
echo "Creando respaldo"

mysqldump -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" >"$BACKUP_DIR/$DB_NAME-$DATE.sql"
echo "$(date) - Respaldo creado" >> logs.txt


echo "Comprimiendo respaldo"
gzip "$BACKUP_DIR/$DB_NAME-$DATE.sql"
echo "$(date) - backup comprimido" >> logs.txt


echo "Encriptando respaldo"
gpg -c "$BACKUP_DIR/$DB_NAME-$DATE.sql.gz"
echo "$(date) - backup encriptado" >> logs.txt


echo "Enviando respaldo"
scp "$BACKUP_DIR/$DB_NAME-$DATE.sql.gz.gpg" usuario@ip:/ruta/
echo "$(date) - Respaldo enviado" >> logs.txt


echo "Eliminando respaldos antiguos"
find "$BACKUP_DIR" -name "*.gpg" -mtime +7 -exec rm {} \;
echo "$(date) - Respaldos antiguos eliminados" >> logs.txt
echo "Backup Terminado"
