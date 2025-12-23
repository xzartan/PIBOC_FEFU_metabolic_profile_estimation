outfolder=/mnt/Linux_files/FEFU_analysis/MEROPS_analysis
mkdir $outfolder/Phytase_outs
mkdir $outfolder/Phytase_tables
while read line; do
mkdir $outfolder/Phytase_outs/$line
mkdir $outfolder/Phytase_tables/$line
mkdir $outfolder/$line/Phytase
folder=/mnt/Linux_files/FEFU_analysis/RAST_proteomes/$line
for file in $folder/*.faa; do
name=$(basename $file .faa)
hmmsearch --tblout $outfolder/Phytase_tables/$line/$(basename $file .faa)_table.txt -o $outfolder/Phytase_outs/$line/$(basename $file .faa)_out.txt --noali --cpu 18 -E 0.0005 /mnt/Linux_files/Databases/Phytase/Phytase.hmm $file
awk -F '-' '!a[$1]++' $outfolder/Phytase_tables/$line/$(basename $file .faa)_table.txt > $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i '1,2d' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i '$d' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i "1i #target_name accession query_name accession E-value score bias E-value score bias exp reg clu ov env dom rep inc description_of_target" $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i "1i $name" $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -E -i 's/[[:space:]]+/ /g' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i '$d' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -E 's/ /\t/g' $outfolder/tmp/$(basename $file .faa)_table_unique.txt > $outfolder/$line/Phytase/$(basename $file .faa)_Phytase.tsv
sed -E 's/ /,/g' $outfolder/tmp/$(basename $file .faa)_table_unique.txt > $outfolder/$line/Phytase/$(basename $file .faa)_Phytase.csv
rm $outfolder/tmp/$(basename $file .faa)_table_unique.txt
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt

outfolder=/mnt/Linux_files/FEFU_analysis/Analysis
while read line; do
folder=$outfolder/$line/Phytase
for file in $folder/*.tsv; do
head -n -9 $file > tmp.txt && mv tmp.txt $file
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt


outfolder=/mnt/Linux_files/FEFU_analysis/Analysis
while read line; do
folder=$outfolder/$line/Phytase
for file in $outfolder/Phytase_tables/$line/*.txt; do
name=$(basename $file _table.txt)
sed 's/#//g' $file > $outfolder/Phytase_tables/tmp.txt
sed -i 's/target_name/#target_name/g' $outfolder/Phytase_tables/tmp.txt
sed -i "1i $name" $outfolder/Phytase_tables/tmp.txt
\cp  $outfolder/Phytase_tables/tmp.txt $folder/$(basename $file _table.txt)_Phytase.tsv
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt

outfolder=/mnt/Linux_files/FEFU_analysis/Analysis
while read line; do
folder=$outfolder/$line/Phytase
for file in $folder/*.tsv; do
name=$(basename $file _table.txt)
cut -f1-19 $file > $folder/tmp.tsv && mv $folder/tmp.tsv $file
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt