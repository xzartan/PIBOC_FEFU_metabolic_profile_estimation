outfolder=/mnt/Linux_files/FEFU_analysis/MEROPS_analysis
mkdir $outfolder/MEROPS_outs
mkdir $outfolder/MEROPS_tables
mkdir $outfolder/tmp
while read line; do
mkdir $outfolder/MEROPS_outs/$line
mkdir $outfolder/MEROPS_tables/$line
mkdir $outfolder/$line
mkdir $outfolder/$line/MEROPS
folder=/mnt/Linux_files/FEFU_analysis/RAST_proteomes/$line
for file in $folder/*.faa; do
name=$(basename $file .faa)
hmmscan --tblout $outfolder/MEROPS_tables/$line/$(basename $file .faa)_table.txt -o $outfolder/MEROPS_outs/$line/$(basename $file .faa)_out.txt --noali --cpu 18 -E 0.00005 /mnt/Linux_files/Databases/MEROPS/Database/MEROPS.hmm $file
awk -F '-' '!a[$2]++' $outfolder/MEROPS_tables/$line/$(basename $file .faa)_table.txt > $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i '1,2d' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i '$d' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i "1i #target_name accession query_name accession E-value score bias E-value score bias exp reg clu ov env dom rep inc description_of_target" $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -i "1i $name" $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -E -i 's/[[:space:]]+/ /g' $outfolder/tmp/$(basename $file .faa)_table_unique.txt
sed -E 's/ /\t/g' $outfolder/tmp/$(basename $file .faa)_table_unique.txt > $outfolder/$line/MEROPS/$(basename $file .faa)_MEROPS.tsv
sed -E 's/ /,/g' $outfolder/tmp/$(basename $file .faa)_table_unique.txt > $outfolder/$line/MEROPS/$(basename $file .faa)_MEROPS.csv
rm $outfolder/tmp/$(basename $file .faa)_table_unique.txt
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt
