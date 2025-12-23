outfolder=/mnt/Linux_files/FEFU_analysis/Analysis
cd /mnt/Linux_files/cupp
while read line; do
mkdir $outfolder/$line/cupp
folder=/mnt/Linux_files/FEFU_analysis/RAST_proteomes/$line
for file in $folder/*.faa; do
name=$(basename $file .faa)
./cupp --query $file --library /mnt/Linux_files/Databases/cupp_lib/lib/2023_CUPP_lib_CUPPlibrary.lib --cwd $outfolder/$line/cupp -n 18
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt


while read line; do
folder=/mnt/Linux_files/FEFU_analysis/Analysis/$line/cupp
for file in $folder/*.tsv; do
name=$(basename $file .faa.tsv)
mv $file $folder/$name'.tsv'
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt
