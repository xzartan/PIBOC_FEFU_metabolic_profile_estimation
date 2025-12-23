outfolder=/mnt/Linux_files/FEFU_analysis/Analysis
mkdir $outfolder/MacSyFinder
while read line; do
mkdir $outfolder/MacSyFinder/$line
folder=/mnt/Linux_files/FEFU_analysis/RAST_proteomes/$line
for file in $folder/*.faa; do
name=$(basename $file .faa)
mkdir $outfolder/MacSyFinder/$line/$name
macsyfinder --db-type unordered --sequence-db $file --models-dir /home/ramanjaro/Documents/macsylib --models TXSScan all --multi-loci TXSScan/T9SS  -w 19 -o $outfolder/MacSyFinder/$line/$name
rm -r $outfolder/MacSyFinder/$line/$name/hmmer_results
sed -i '1,2d' $outfolder/MacSyFinder/$line/$name/all_systems.tsv
sed -i '1,2d' $outfolder/MacSyFinder/$line/$name/all_systems.tsv
sed -i "1i $name" $outfolder/MacSyFinder/$line/$name/all_systems.tsv
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt

while read line; do
folder=/mnt/Linux_files/FEFU_analysis/Analysis/$line/TXSS
for dir in "$folder"/*; do
mv $dir/all_systems.tsv $folder/$(basename $dir).tsv
rm -r $dir/
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt

while read line; do
folder=/mnt/Linux_files/FEFU_analysis/Analysis/$line/TXSS
for dir in "$folder"/*; do
rm -r $dir/
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt