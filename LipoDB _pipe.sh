outfolder=/mnt/Linux_files/FEFU_analysis/MEROPS_analysis
mkdir $outfolder/LipoDB_outs
mkdir $outfolder/LipoDB_tables
while read line; do
mkdir $outfolder/LipoDB_outs/$line
mkdir $outfolder/LipoDB_tables/$line
mkdir $outfolder/$line/LipoDB
folder=/mnt/Linux_files/FEFU_analysis/RAST_proteomes/$line
for file in $folder/*.faa; do
name=$(basename $file .faa)
hmmscan --tblout $outfolder/LipoDB_tables/$line/$(basename $file .faa)_table_clust.txt -o $outfolder/LipoDB_outs/$line/$(basename $file .faa)_out_clust.txt --noali --cpu 18 -E 0.0005 /mnt/Linux_files/Databases/LipoDB/clustalw-pHMMs.hmm $file
awk -F '-' '!a[$2]++' $outfolder/LipoDB_tables/$line/$(basename $file .faa)_table_clust.txt > $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i '1,2d' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i '$d' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i "1i #target_name accession query_name accession E-value score bias E-value score bias exp reg clu ov env dom rep inc description_of_target" $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i "1i $name" $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -E -i 's/[[:space:]]+/ /g' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i '$d' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -E 's/ /\t/g' $outfolder/tmp/$(basename $file .faa)_table_unique.txt > $outfolder/$line/LipoDB/$(basename $file .faa)_lipo1.tsv
sed -E 's/ /,/g' $outfolder/tmp/$(basename $file .faa)_table_unique.txt > $outfolder/$line/LipoDB/$(basename $file .faa)_lipo1.csv
rm $outfolder/tmp/$(basename $file .faa)_table_unique.txt
hmmscan --tblout $outfolder/LipoDB_tables/$line/$(basename $file .faa)_table_Lipopfam.txt -o $outfolder/LipoDB_outs/$line/$(basename $file .faa)_out_Lipopfam.txt --noali --cpu 18 -E 0.0005 /mnt/Linux_files/Databases/LipoDB/Lipopfam-pHMMs.hmm $file
awk -F '-' '!a[$2]++' $outfolder/LipoDB_tables/$line/$(basename $file .faa)_table_Lipopfam.txt > $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i '1,2d' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i '$d' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -E -i 's/[[:space:]]+/ /g' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i '$d' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -E 's/ /\t/g' $outfolder/tmp/$(basename $file .faa)_table_unique.txt > $outfolder/$line/LipoDB/$(basename $file .faa)_lipo2.tsv
sed -E 's/ /,/g' $outfolder/tmp/$(basename $file .faa)_table_unique.txt > $outfolder/$line/LipoDB/$(basename $file .faa)_lipo2.csv
rm $outfolder/tmp/$(basename $file .faa)_table_unique.txt
cat $outfolder/$line/LipoDB/$(basename $file .faa)_lipo1.tsv $outfolder/$line/LipoDB/$(basename $file .faa)_lipo2.tsv > $outfolder/$line/LipoDB/$(basename $file .faa)_lipoDB.tsv
cat $outfolder/$line/LipoDB/$(basename $file .faa)_lipo1.csv $outfolder/$line/LipoDB/$(basename $file .faa)_lipo2.csv > $outfolder/$line/LipoDB/$(basename $file .faa)_lipoDB.csv
rm $outfolder/$line/LipoDB/$(basename $file .faa)_lipo1.tsv
rm $outfolder/$line/LipoDB/$(basename $file .faa)_lipo1.csv
rm $outfolder/$line/LipoDB/$(basename $file .faa)_lipo2.tsv
rm $outfolder/$line/LipoDB/$(basename $file .faa)_lipo2.csv
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt
