#!/bin/bash

# Script para convertir archivos HTML de templates a páginas Astro

# Verificar que existe la carpeta templates
if [ ! -d "templates" ]; then
    echo "Error: La carpeta 'templates' no existe"
    exit 1
fi

# Crear la carpeta src/pages si no existe
mkdir -p src/pages

# Procesar cada archivo .html en la carpeta templates
for html_file in templates/*.html; do
    # Verificar que existen archivos .html
    if [ ! -f "$html_file" ]; then
        echo "No se encontraron archivos .html en templates/"
        continue
    fi
    
    # Obtener el nombre base del archivo (sin extensión y sin ruta)
    filename=$(basename "$html_file" .html)
    
    # Crear la carpeta para la página
    page_dir="src/pages/$filename"
    mkdir -p "$page_dir"
    
    # Ruta del archivo de destino
    astro_file="$page_dir/index.astro"
    
    echo "Procesando: $html_file -> $astro_file"
    
    # Contar líneas totales del archivo HTML
    total_lines=$(wc -l < "$html_file")
    
    # Calcular la línea final (total - 425)
    end_line=$((total_lines - 425))
    
    # Verificar que tenemos suficientes líneas
    if [ $end_line -lt 393 ]; then
        echo "Advertencia: $html_file tiene muy pocas líneas. Se copiará desde línea 393 hasta el final disponible."
        end_line=$total_lines
    fi
    
    # Crear el archivo .astro
    {
        echo "---"
        echo "import MainLayout from '../../layouts/main.astro';"
        echo "import Header from '../../components/header/index.astro';"
        echo "import Footer from '../../components/footer/index.astro';"
        echo "---"
        echo ""
        echo "<MainLayout>"
        echo "  <Header />"
        
        # Extraer líneas desde la 393 hasta (total - 425)
        sed -n "393,${end_line}p" "$html_file"
        
        echo "  <Footer />"
        echo "</MainLayout>"
    } > "$astro_file"
    
    echo "✓ Creado: $astro_file"
done

echo "Conversión completada!"