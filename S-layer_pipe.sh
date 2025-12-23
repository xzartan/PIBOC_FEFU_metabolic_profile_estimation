outfolder=/mnt/Linux_files/FEFU_analysis/Analysis
mkdir $outfolder/S-layer_outs
mkdir $outfolder/S-layer_tables
while read line; do
mkdir $outfolder/S-layer_outs/$line
mkdir $outfolder/S-layer_tables/$line
mkdir $outfolder/$line/S-layer
folder=/mnt/Linux_files/FEFU_analysis/RAST_proteomes/$line
for file in $folder/*.faa; do
name=$(basename $file .faa)
hmmsearch --tblout $outfolder/S-layer_tables/$line/$(basename $file .faa)_table.txt -o $outfolder/S-layer_outs/$line/$(basename $file .faa)_out.txt --noali --cpu 18 -E 0.0005 /mnt/Linux_files/Databases/S-layer/HMM_profiles/S-layer_profile.hmm $file
head -n -8 $outfolder/S-layer_tables/$line/$(basename $file .faa)_table.txt > $outfolder/S-layer_tables/$line/tmp.txt
awk -F '-' '!a[$1]++' $outfolder/S-layer_tables/$line/tmp.txt > $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i '1,2d' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i '1d' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i "1i #target_name accession query_name accession E-value score bias E-value score bias exp reg clu ov env dom rep inc description_of_target" $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i "1i $name" $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -E -i 's/[[:space:]]+/ /g' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i '$d' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -E 's/ /\t/g' $outfolder/tmp/$(basename $file .faa)_table_unique.txt > $outfolder/$line/S-layer/$(basename $file .faa)_S-layer.tsv
sed -E 's/ /,/g' $outfolder/tmp/$(basename $file .faa)_table_unique.txt > $outfolder/$line/S-layer/$(basename $file .faa)_S-layer.csv
rm $outfolder/tmp/$(basename $file .faa)_table_unique.txt
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt


outfolder=/mnt/Linux_files/FEFU_analysis/Analysis
while read line; do
folder=$outfolder/$line/S-layer
for file in $folder/*.tsv; do
name=$(basename $file _table.txt)
cut -f1-19 $file > $folder/tmp.tsv && mv $folder/tmp.tsv $file
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt


outfolder=/mnt/Linux_files/FEFU_analysis/Analysis
while read line; do
folder=$outfolder/$line/S-layer
for file in $outfolder/S-layer_tables/$line/*.txt; do
name=$(basename $file _table.txt)
sed 's/#//g' $file > $outfolder/S-layer_tables/tmp.txt
sed -i 's/target_name/#target_name/g' $outfolder/S-layer_tables/tmp.txt
sed -i "1i $name" $outfolder/S-layer_tables/tmp.txt
\cp  $outfolder/S-layer_tables/tmp.txt $folder/$(basename $file _table.txt)_S-layer.tsv
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt

outfolder=/mnt/Linux_files/FEFU_analysis/Analysis
while read line; do
folder=$outfolder/$line/S-layer
for file in $folder/*.tsv; do
head -n -9 $file > tmp.txt && mv tmp.txt $file
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt
