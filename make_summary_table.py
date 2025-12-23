import os
import pandas as pd
import numpy as np
import re

datafold = str("/mnt/Linux_files/FEFU_analysis/Analysis")
protfold = str("/mnt/Linux_files/FEFU_analysis/RAST_proteomes")
folders = ["Alphaproteobacteria", "Bacillota","Bacteroidota", "Gammaproteobacteria"]
databases = ["LipoDB", "MEROPS", "Phytase", "Cobalamin", "Phylloquinone", "Tetrahydrofolate", "Thiamine", "TXSS", "cupp", "S-layer"]
outname = '/mnt/Linux_files/FEFU_analysis/Summary_analysis_table.tsv'
outname2 = '/mnt/Linux_files/FEFU_analysis/Tmp_table.tsv'
cleanout = '/mnt/Linux_files/FEFU_analysis/Summary_analysis_table_clean.tsv'
outnametest = '/mnt/Linux_files/FEFU_analysis/Summary_analysis_table_test.tsv'
thr_eval_lipo = 10**-20
thr_eval_prot = 10**-49
thr_eval_phy = 10**-50
thr_eval_slay = 10**-3

with open('/mnt/Linux_files/FEFU_analysis/LipoDB_families.txt', 'r') as reading:
	lipodb = reading.readlines()
	lipodb = [item.strip() for item in lipodb]
with open('/mnt/Linux_files/FEFU_analysis/MEROPS_needed_fams.txt', 'r') as reading:
	MEROPS = reading.readlines()
	MEROPS = [item.strip() for item in MEROPS]
with open('/mnt/Linux_files/FEFU_analysis/Vitamins_txts/KOs/Cobalamin_KOs.txt', 'r') as reading:
	cob = reading.readlines()
	cob = [item.strip() for item in cob]
with open('/mnt/Linux_files/FEFU_analysis/Vitamins_txts/KOs/Phylloquinone_KOs.txt', 'r') as reading:
	phy = reading.readlines()
	phy = [item.strip() for item in phy]
with open('/mnt/Linux_files/FEFU_analysis/Vitamins_txts/KOs/Tetrahydrofolate_KOs.txt', 'r') as reading:
	tet = reading.readlines()
	tet = [item.strip() for item in tet]
with open('/mnt/Linux_files/FEFU_analysis/Vitamins_txts/KOs/Thiamine_KOs.txt', 'r') as reading:
	thi = reading.readlines()
	thi = [item.strip() for item in thi]
with open('/mnt/Linux_files/FEFU_analysis/TXSS_list.txt', 'r') as reading:
	txss = reading.readlines()
	txss = [item.strip() for item in txss]
with open('/mnt/Linux_files/FEFU_analysis/cupp_names.txt', 'r') as reading:
	cupp = reading.readlines()
	cupp = [item.strip() for item in cupp]
more_args = ["Cobalamin", "Phylloquinone", "Tetrahydrofolate", "Thiamine", "Phytase", "S-layer"]
finlist = lipodb + MEROPS + txss + cupp + more_args
strains=[]

for folder in folders:
	protfolder = protfold + "/" + folder
	strains.append(folder)
	for genome in os.listdir(protfolder):
		if genome.endswith(".faa"):
			genname = os.path.abspath(genome)
			basegenname = os.path.splitext(os.path.basename(genname))[0]
			strains.append(basegenname)

zero_data = np.zeros(shape=(len(strains), len(finlist)))
df = pd.DataFrame(zero_data, index=strains, columns=finlist)
df.index.name = 'Strain_name'
df.to_csv(outnametest, sep='\t')

for folder in folders:
	datafolder = datafold + "/" + folder
	for database in databases:
		datafolder = datafold + "/" + folder + "/" + database +"/"
		os.chdir(datafolder)
		for instance in os.listdir(datafolder):
			if instance.endswith(".tsv"):
				filename = os.path.abspath(instance)
				basename = os.path.splitext(os.path.basename(filename))[0]
				if database == "LipoDB" and basename[:-7] in df.index:
					basename = basename[:-7]
					df2 = pd.read_csv(filename, sep='\t', usecols=['#target_name', 'accession', 'query_name', 'E-value', 'score'], skiprows=1, index_col=['#target_name'])
					df2.to_csv(outname2, sep='\t')
					for lipase in lipodb:
						mask = None
						row_pos = None
						mask = df2.index == lipase
						row_pos = np.flatnonzero(mask)
						if row_pos is not None:
							for row in row_pos:
								evalue = df2.iloc[row, 2].astype(float)
								if evalue < thr_eval_lipo:
									df.at[basename, lipase] += 1
								else:
									continue
				elif database == "MEROPS" and basename[:-7] in df.index:
					basename = basename[:-7]
					df2 = pd.read_csv(filename, sep='\t', usecols=['#target_name', 'accession', 'query_name', 'E-value', 'score'], skiprows=1, index_col=['#target_name'])
					df2.to_csv(outname2, sep='\t')
					for protease in MEROPS:
						mask = None
						row_pos = None
						pattern = None
						pattern = re.escape(protease.lower()) + r'.?'
						mask = df2.index.str.match(pattern, case=False)
						row_pos = np.flatnonzero(mask)
						if row_pos is not None:
							for row in row_pos:
								evalue = df2.iloc[row, 2].astype(float)
								if evalue < thr_eval_prot:
									df.at[basename, protease] += 1
								else:
									continue
				elif database == "Phytase" and basename[:-8] in df.index:
					basename = basename[:-8]
					df2 = pd.read_csv(filename, sep='\t', usecols=['#target_name', 'accession', 'query_name', 'E-value', 'score'], skiprows=1, index_col=['#target_name'])
					df2.to_csv(outname2, sep='\t')
					mask = None
					row_pos = None
					pattern = None
					pattern = re.escape('Phytase') + r'.?'
					mask = df2['query_name'].str.match('Phytase', case=False)
					row_pos = np.flatnonzero(mask)
					if row_pos is not None:
						for row in row_pos:
							evalue = df2.iloc[row, 2].astype(float)
							if evalue < thr_eval_phy:
								df.at[basename, "Phytase"] += 1
							else:
								continue
				elif database == "Cobalamin" and basename[:-10] in df.index:
					basename = basename[:-10]
					if os.path.isfile(filename) and os.path.getsize(filename) > 0:
						with open(filename, 'r') as f:
							next(f)
							for line in f:
								if line.strip():
									df.at[basename, "Cobalamin"] += 1
				elif database == "Phylloquinone" and basename[:-14] in df.index:
					basename = basename[:-14]
					if os.path.isfile(filename) and os.path.getsize(filename) > 0:
						with open(filename, 'r') as f:
							next(f)
							for line in f:
								if line.strip():
									df.at[basename, "Phylloquinone"] += 1
				elif database == "Tetrahydrofolate" and basename[:-17] in df.index:
					basename = basename[:-17]
					if os.path.isfile(filename) and os.path.getsize(filename) > 0:
						with open(filename, 'r') as f:
							next(f)
							for line in f:
								if line.strip():
									df.at[basename, "Tetrahydrofolate"] += 1
				elif database == "Thiamine" and basename[:-9] in df.index:
					basename = basename[:-9]
					if os.path.isfile(filename) and os.path.getsize(filename) > 0:
						with open(filename, 'r') as f:
							next(f)
							for line in f:
								if line.strip():
									df.at[basename, "Thiamine"] += 1
				elif database == "TXSS" and basename in df.index:
					if os.path.isfile(filename) and os.path.getsize(filename) > 0:
						df2 = pd.read_csv(filename, sep='\t', usecols=['replicon', 'hit_id', 'gene_name', 'hit_pos'], skiprows=2, index_col=['replicon'])
						df2.to_csv(outname2, sep='\t')
						for txs in txss:
							mask = None
							row_pos = None
							pattern = None
							pattern = re.escape(txs.lower()) + r'.*?'
							mask = df2['gene_name'].str.match(pattern, case=False)
							row_pos = np.flatnonzero(mask)
							if row_pos is not None:
								for row in row_pos:
									df.at[basename, txs] += 1
				elif database == "cupp" and basename in df.index:
					df2 = pd.read_csv(filename, sep='\t', usecols=['#Significant', 'Accession', 'Family', 'CUPP_Group', 'CUPP_Branch', 'Score'], skiprows=4, index_col=['Accession'])
					df2.to_csv(outname2, sep='\t')
					for gt in cupp:
						mask = None
						row_pos = None
						pattern = None
						pattern = re.escape(gt.lower()) + r'.*?'
						mask = df2['CUPP_Group'].str.match(pattern, case=False)
						row_pos = np.flatnonzero(mask)
						if row_pos is not None:
							for row in row_pos:
								validity = df2.iloc[row, 0]
								if validity != '!':
									df.at[basename, gt] += 1
								else:
									continue
				elif database == "S-layer" and basename[:-8] in df.index:
					basename = basename[:-8]
					df2 = pd.read_csv(filename, sep='\t', usecols=['#target_name', 'accession', 'query_name', 'E-value', 'score'], skiprows=1, index_col=['#target_name'])
					df2.to_csv(outname2, sep='\t')
					mask = None
					row_pos = None
					pattern = None
					pattern = re.escape('S-layer') + r'.*?'
					if df2['query_name'].notna().any():
						mask = df2['query_name'].str.match(pattern, case=False)
						row_pos = np.flatnonzero(mask)
						if row_pos is not None:
							for row in row_pos:
								evalue = df2.iloc[row, 2].astype(float)
								if evalue < thr_eval_slay:
									df.at[basename, "S-layer"] += 1
								else:
									continue

	
	
cleandf = df.loc[:, (df != 0).any(axis=0)]
df.to_csv(outname, sep='\t')
cleandf.to_csv(cleanout, sep='\t')
							
							
