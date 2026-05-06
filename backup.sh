#!/bin/bash
touch logs.txt


echo "variables de configuracion"
DB_USER="alejo"
DB_PASSWORD="1234r"
DB_NAME="Venta_Autos"

BACKUP_DIR="$HOME/backups"
DATE=$(date +%y-%m-%d_%H-%M-%S)
echo "$(date '+%d/%m/%Y %H:%M:%S') - Conexion lista" >> logs.txt

echo "Crear carpeta de backups"
mkdir -p "$BACKUP_DIR"
echo "$(date '+%d/%m/%Y %H:%M:%S') - Carpeta creada" >> logs.txt

echo "Creando respaldo"
mysqldump -u $DB_USER -p$DB_PASSWORD $DB_NAME>"$BACKUP_DIR/$DB_NAME-$DATE.sql"
echo "$(date '+%d/%m/%Y %H:%M:%S') - Respaldo creado" >> logs.txt


echo "Comprimir respaldo"
gzip "$BACKUP_DIR/$DB_NAME-$DATE.sql"
echo "$(date '+%d/%m/%Y %H:%M:%S') - Archivo Comprimido" >> logs.txt


echo "Eliminar respaldos antiguos"
find "$BACKUP_DIR" -type f -name "*.gz" -mtime +7 -exec rm {} \;
echo "$(date '+%d/%m/%Y %H:%M:%S') - Archvio eliminado por antiguedad" >> logs.txt

echo "resplado completo"
