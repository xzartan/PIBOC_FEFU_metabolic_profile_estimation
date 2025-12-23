folder=/mnt/Linux_files/HTTP_extraction
while read line; do
curl -s "https://www.ebi.ac.uk/merops/cgi-bin/famsum?family=$line" > $folder/tmp.txt
grep -w "Summary for family" $folder/tmp.txt >> $folder/result.txt
grep -w  "Content of family" $folder/tmp.txt >> $folder/result.txt
grep -w  "History" $folder/tmp.txt >> $folder/result.txt
grep -w  "Active site" $folder/tmp.txt >> $folder/result.txt
grep -w "Biological functions" $folder/tmp.txt >> $folder/result.txt
echo "\n" >> $folder/result.txt
done < /mnt/Linux_files/HTTP_extraction/needed_fams.txt
sed -i 's/<li><a href="\/merops\/cgi-bin\/name_index?id=P;action=A">Name<\/a><\/li>//g' $folder/result.txt
sed -i 's/<tr><td class=\"shade\" style=\"width: 20%;\">//g' $folder/result.txt
sed -i 's/<div><h2>//g' $folder/result.txt
sed -i 's/<\/h2><\/div><style>//g' $folder/result.txt
sed -i 's/<\/td><th class=\"noshade\">/:/g' $folder/result.txt
sed -i 's/<\/td><td class=\"noshade\">/:/g' $folder/result.txt
sed -i 's/<span class=active_site>//g' $folder/result.txt
sed -i 's/<\/span>&nbsp//g' $folder/result.txt
sed -i 's/<\/td><td class=\"noshade\" colspan=\"2\">/:/g' $folder/result.txt
sed -i 's/<a href="\/merops\/cgi-bin\/famsum?family=//g' $folder/result.txt
sed -i '/<img src=/{N; s/<img src=.*align=\"top\">//}' $folder/result.txt
sed -i 's/<a class=\"inline\" href=\"\/merops\/cgi-bin\/refs?id=............\">//g' $folder/result.txt
sed -i 's/<\/a>//g' $folder/result.txt
sed -i 's/<\/td><\/tr>//g' $folder/result.txt
sed -i 's/<\/th><\/tr>//g' $folder/result.txt
sed -i 's/<i>//g' $folder/result.txt
sed -i 's/<\/i>//g' $folder/result.txt
sed -i 's/<tr><td class=\"shade\" stype=\"width: 20%;\"//g' $folder/result.txt
sed -i 's/<b>D<\/b>//g' $folder/result.txt
sed -i 's/>//g' $folder/result.txt
sed -i '/^[[:space:]]/{N; s/^[[:space:]].*<\/b<\/td//}' $folder/result.txt
sed -i 's/<b//g' $folder/result.txt
sed -i 's/<\/b//g' $folder/result.txt
sed -i '/<a href=/{N; s/<a href=.*\")//}' $folder/result.txt
sed -i '/<a href=/{N; s/<a href=.*\"//}' $folder/result.txt
sed -i 's/<span class=metal_ligand//g' $folder/result.txt




grep -w "NAME" /mnt/Linux_files/Databases/MEROPS/Database/MEROPS.hmm > /mnt/Linux_files/FEFU_analysis/test.txt
