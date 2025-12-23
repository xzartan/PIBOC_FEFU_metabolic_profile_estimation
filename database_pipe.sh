foldname=/mnt/Linux_files/MEROPS
mkdir $foldname/Dist_matrix
mkdir $foldname/Trees
mkdir $foldname/Alignments
for file in $foldname/*.fasta; do
	clustalo -i $file -t Protein --distmat-out=$foldname/Dist_matrix/"$(basename $file .fasta)"_distmat.txt --guidetree-out=$foldname/Trees/"$(basename $file .fasta)".nwk --full  --full-iter --clustering-out=/$foldname/"$(basename $file .fasta)"_clu.txt --use-kimura -o $foldname/Alignments/"$(basename $file .fasta)"_aligned.st --outfmt=st --threads=18
done
mkdir HMM_profiles
foldname=/mnt/Linux_files/MEROPS
for file in $foldname/Alignments/*.st; do
 	hmmbuild $foldname/HMM_profiles/"$(basename $file _aligned.st)"_profile.hmm $file
done
