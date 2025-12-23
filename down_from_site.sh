wget -r -np -nd https://ftp.ebi.ac.uk/pub/databases/merops/current_release/seqlib/
grep -oP "href=\"\K[^\"]+" index.html > links.txt
while read line; do
wget -r -np -nd https://ftp.ebi.ac.uk/pub/databases/merops/current_release/seqlib/$line
done < links.txt

for file in /mnt/Linux_files/MEROPS/*.lib; do
mv $file $(basename $file .lib).fasta
done
