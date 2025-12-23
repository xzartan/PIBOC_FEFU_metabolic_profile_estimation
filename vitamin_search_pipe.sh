while read line; do
mkdir /mnt/Linux_files/FEFU_analysis/EggNogg/$line'_vitamins'
mkdir /mnt/Linux_files/FEFU_analysis/EggNogg/$line'_vitamins'/gene_names
mkdir /mnt/Linux_files/FEFU_analysis/EggNogg/$line'_vitamins'/KOs
ingene=/mnt/Linux_files/FEFU_analysis/Vitamins_txts/gene_names
inKOs=/mnt/Linux_files/FEFU_analysis/Vitamins_txts/KOs
folder=/mnt/Linux_files/FEFU_analysis/EggNogg/$line
outgene=/mnt/Linux_files/FEFU_analysis/EggNogg/$line'_vitamins'/gene_names
outKOs=/mnt/Linux_files/FEFU_analysis/EggNogg/$line'_vitamins'/KOs
for file in $folder/*.emapper.annotations; do
for file2 in $ingene/*.txt; do
if [ ! -d $outgene/$(basename $file2 _gene_names.txt) ]; then
mkdir $outgene/$(basename $file2 _gene_names.txt)
fi
outfile=$outgene/$(basename $file2 _gene_names.txt)/$(basename $file .emapper.annotations)'_'$(basename $file2 _gene_names.txt).tsv
grep -f $file2 $file >> $outfile
sort -n -t $'\t' -k1,1 -o $outfile $outfile
sed -i "1i #query	seed_ortholog	evalue	score	eggNOG_OGs	max_annot_lvl	COG_category	Description	Preferred_name	GOs	EC	KEGG_ko	KEGG_Pathway	KEGG_Module	KEGG_Reaction	KEGG_rclass	BRITE	KEGG_TC	CAZy	BiGG_Reaction	PFAMs" $outfile
sed -i "1i $(basename $file .emapper.annotations)" $outfile
done
for file3 in $inKOs/*.txt; do
if [ ! -d $outKOs/$(basename $file3 _KOs.txt) ]; then
mkdir $outKOs/$(basename $file3 _KOs.txt)
fi
outfile2=$outKOs/$(basename $file3 _KOs.txt)/$(basename $file .emapper.annotations)'_'$(basename $file3 _KOs.txt).tsv
grep -f $file3 $file >> $outfile2
sort -n -t $'\t' -k1,1 -o $outfile2 $outfile2
sed -i "1i #query	seed_ortholog	evalue	score	eggNOG_OGs	max_annot_lvl	COG_category	Description	Preferred_name	GOs	EC	KEGG_ko	KEGG_Pathway	KEGG_Module	KEGG_Reaction	KEGG_rclass	BRITE	KEGG_TC	CAZy	BiGG_Reaction	PFAMs" $outfile2
sed -i "1i $(basename $file .emapper.annotations)" $outfile2
done
done
done < /mnt/Linux_files/FEFU_analysis/RAST_proteomes/ClassesList.txt
