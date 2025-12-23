export PATH=/mnt/Linux_files/miniconda3/envs/eggnog/lib/python3.12/site-packages:/mnt/Linux_files/miniconda3/envs/eggnog/lib/python3.12/site-packages/eggnogmapper/bin:"$PATH"
export EGGNOG_DATA_DIR=/mnt/Linux_files/miniconda3/envs/eggnog/lib/python3.12/site-packages/eggnog-mapper-data
inputfold=/mnt/Linux_files/FEFU_analysis/RAST_proteomes
outfold=/mnt/Linux_files/FEFU_analysis/EggNogg
while read line; do
mkdir $outfold/$line
for file in /mnt/Linux_files/FEFU_analysis/RAST_proteomes/$line/*.faa; do
emapper.py -m mmseqs --dbmem --evalue 0.00001 --seed_ortholog_evalue 0.00001 --pfam_realign realign --itype proteins --cpu 18 -i $file -o $outfold/$line/$(basename $file .faa)
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt