#!/bin/bash

# Пути и настройки
VFDB_ARCHIVE="VFDB_setA_pro.fas.gz"  # Архив с VFDB
VFDB_FASTA="VFDB_setA_pro.fas"       # Распакованная VFDB
QUERY_DIR="./faa_files"              # Папка с протеомами
RESULTS_DIR="./results"              # Папка для результатов
MMSEQS_DB="$RESULTS_DIR/vfdb_db"     # База данных MMseqs2 для VFDB
TMP_DIR="$RESULTS_DIR/tmp"           # Временная папка

# Параметры поиска
E_VALUE="1e-10"
MIN_SEQ_ID="0.7"
COVERAGE="0.8"
COV_MODE="1"

# Создаем папки для результатов
mkdir -p "$RESULTS_DIR" "$TMP_DIR"

# Активируем окружение conda
eval "$(conda shell.bash hook)"
conda activate mmseqs2

# Распаковываем VFDB если нужно
if [ ! -f "$VFDB_FASTA" ]; then
    echo "Распаковываем VFDB базу данных..."
    gunzip -c "$VFDB_ARCHIVE" > "$VFDB_FASTA"
fi

# Создаем базу данных MMseqs2 из VFDB
if [ ! -s "${MMSEQS_DB}.dbtype" ]; then
    echo "Создаем базу данных MMseqs2 из VFDB..."
    mmseqs createdb "$VFDB_FASTA" "$MMSEQS_DB"
fi

# Файлы для результатов
DETAILED_CSV="$RESULTS_DIR/virulence_factors_detailed.csv"
FORMATTED_CSV="$RESULTS_DIR/virulence_factors_formatted.csv"
COUNT_CSV="$RESULTS_DIR/virulence_factors_count.csv"

# Заголовки для CSV файлов
echo "strain,gene_id,virulence_factor,score,evalue" > "$DETAILED_CSV"
echo "strain,virulence_factors_list" > "$FORMATTED_CSV"
echo "strain,count" > "$COUNT_CSV"

# Обрабатываем каждый FASTA файл в папке с протеомами
for proteome_file in "$QUERY_DIR"/*.faa; do
    if [ ! -f "$proteome_file" ]; then
        echo "В папке $QUERY_DIR не найдено .faa файлов"
        continue
    fi
    
    # Извлекаем название штамма из имени файла
    strain_name=$(basename "$proteome_file" .faa)
    echo "Обрабатываем протеом: $strain_name"
    
    # Временные файлы для этого протеома
    QUERY_DB="$TMP_DIR/query_${strain_name}_db"
    ALIGN_RESULTS="$TMP_DIR/align_${strain_name}"

    # Создаем базу данных для протеома
    mmseqs createdb "$proteome_file" "$QUERY_DB"
    
    # Выполняем поиск со строгими параметрами
    mmseqs search "$QUERY_DB" "$MMSEQS_DB" "$ALIGN_RESULTS" "$TMP_DIR" \
        -e $E_VALUE \
        --min-seq-id $MIN_SEQ_ID \
        --cov-mode $COV_MODE \
        -c $COVERAGE \
        --max-seqs 1
    
    # Конвертируем результаты в TSV с ID генов
    mmseqs convertalis "$QUERY_DB" "$MMSEQS_DB" "$ALIGN_RESULTS" "${ALIGN_RESULTS}.tsv" \
        --format-output "query,target,evalue"
    
    # Обрабатываем результаты и добавляем в CSV
    if [ -f "${ALIGN_RESULTS}.tsv" ] && [ -s "${ALIGN_RESULTS}.tsv" ]; then
        # Обрабатываем результаты с сохранением ID гена
        awk -F'\t' -v strain="$strain_name" '
        {
            gene_id = $1;      # ID гена из протеома
            factor = $2;       # Фактор вирулентности из VFDB
            evalue = $3;       # E-value
            
            # Конвертируем e-value в score (чем меньше e-value, тем выше score)
            if (evalue > 0) {
                score = -log(evalue);
            } else {
                score = 1000; # Очень высокий score для e-value = 0
            }
            
            # Сохраняем детальную информацию
            print strain "," gene_id "," factor "," score "," evalue;
        }' "${ALIGN_RESULTS}.tsv" >> "$DETAILED_CSV"
        
        echo "  Найдено хитов: $(wc -l < "${ALIGN_RESULTS}.tsv")"
    else
        echo "  Для штамма $strain_name не найдено результатов"
    fi
    
    # Очищаем временные файлы для этого протеома
    rm -rf "${QUERY_DB}".* "${ALIGN_RESULTS}"*
done

# Форматируем итоговые результаты
echo "Форматируем итоговые результаты..."

# Создаем форматированный файл с группировкой по штаммам
awk -F',' '
NR > 1 && $1 != "" {
    strain = $1;
    gene_id = $2;
    factor = $3;
    score = sprintf("%.2f", $4);
    
    # Создаем запись: фактор (score) [gene_id]
    factor_entry = factor " (" score ") [" gene_id "]";
    
    # Добавляем фактор в список для этого штамма
    if (strain in factors) {
        factors[strain] = factors[strain] ", " factor_entry;
    } else {
        factors[strain] = factor_entry;
    }
    
    # Подсчитываем уникальные факторы для каждого штамма
    factor_key = strain "|" factor;
    if (!(factor_key in unique_factors)) {
        unique_factors[factor_key] = 1;
        count[strain]++;
    }
}
END {
    # Записываем форматированные результаты
    for (strain in factors) {
        print strain ",\"" factors[strain] "\"";
    }
}' "$DETAILED_CSV" > "$FORMATTED_CSV"

# Создаем файл с количеством уникальных факторов
awk -F',' '
NR > 1 && $1 != "" {
    strain = $1;
    factor = $3;
    factor_key = strain "|" factor;
    if (!(factor_key in seen)) {
        seen[factor_key] = 1;
        count[strain]++;
    }
}
END {
    for (strain in count) {
        print strain "," count[strain];
    }
}' "$DETAILED_CSV" > "$COUNT_CSV"

# Для штаммов без результатов добавляем нулевые счетчики
for proteome_file in "$QUERY_DIR"/*.faa; do
    if [ -f "$proteome_file" ]; then
        strain_name=$(basename "$proteome_file" .faa)
        if ! grep -q "^$strain_name," "$COUNT_CSV"; then
            echo "$strain_name,0" >> "$COUNT_CSV"
        fi
    fi
done

echo "Анализ завершен!"
echo "Детальные результаты с ID генов: $DETAILED_CSV"
echo "Форматированные результаты: $FORMATTED_CSV"
echo "Количественные результаты: $COUNT_CSV"

# Выводим статистику
total_strains=$(find "$QUERY_DIR" -name "*.faa" | wc -l)
strains_with_hits=$(grep -c -v "0$" "$COUNT_CSV")
total_hits=$(awk -F',' 'NR>1 {sum += $2} END {print sum}' "$COUNT_CSV")

echo "Статистика:"
echo "  Всего протеомов: $total_strains"
echo "  Протеомов с находками: $strains_with_hits"
echo "  Всего уникальных факторов вирулентности: $total_hits"
