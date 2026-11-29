#!/usr/bin/env bash
# =============================================================================
# Bash for bioinformatics - cheat sheet
# Everyday command-line work with sequencing data: FASTA, FASTQ, SAM/BAM,
# VCF, BED and GFF/GTF files, plus the standard tools that process them.
#
# This file is meant to be READ, not run top to bottom.
# File names (reads.fastq.gz, genome.fa, sample.bam ...) are placeholders.
# See bash_cheatsheet.sh in this folder for general Bash basics.
# =============================================================================
#
# Common file formats
# ---------------------------------------------------------------------------
#   FASTA  (.fa .fasta .fna)  sequences:   >header line, then sequence lines
#   FASTQ  (.fq .fastq)       reads: 4 lines per read -> @id / sequence / + / quality
#   SAM / BAM / CRAM          aligned reads (BAM = compressed binary SAM)
#   VCF / BCF                 variants (SNPs, indels)
#   BED                       genomic intervals: chrom  start(0-based)  end  [name score strand]
#   GFF3 / GTF                gene annotation (1-based coordinates)
#   Most large files are gzip-compressed (.gz): use zcat / zless / zgrep to read them.


# -----------------------------------------------------------------------------
# 1. Set up a reproducible environment (conda / mamba + bioconda)
# -----------------------------------------------------------------------------
conda create -n bioinfo -c conda-forge -c bioconda \
  fastqc multiqc fastp seqkit samtools bcftools bedtools bwa bowtie2 hisat2 subread salmon sra-tools
conda activate bioinfo
conda env export > environment.yml        # save exact versions for your methods section
conda env create -f environment.yml       # recreate the environment elsewhere
# mamba is a faster drop-in replacement: mamba create / mamba install

# Recommended project layout
mkdir -p project/{raw_data,ref,qc,trimmed,aligned,counts,variants,scripts,logs,results}


# -----------------------------------------------------------------------------
# 2. Downloading data
# -----------------------------------------------------------------------------
wget -c https://example.org/genome.fa.gz           # -c resumes a broken download
curl -L -O https://example.org/annotation.gtf.gz   # -L follows redirects

# Reads from NCBI SRA (sra-tools)
prefetch SRR1234567
fasterq-dump SRR1234567 --split-files --threads 4 -O raw_data/   # paired -> _1 and _2 files
gzip raw_data/SRR1234567_*.fastq

# Many accessions from a list (one per line)
while read -r acc; do
  prefetch "$acc" && fasterq-dump "$acc" --split-files -O raw_data/
done < accessions.txt

# Check that files are complete / not corrupted
md5sum *.fastq.gz > checksums.md5
md5sum -c checksums.md5
gzip -t reads.fastq.gz && echo "gzip OK"


# -----------------------------------------------------------------------------
# 3. Working with compressed files
# -----------------------------------------------------------------------------
zcat reads.fastq.gz | head -n 8          # first 2 reads without unzipping
zless reads.fastq.gz                     # scroll (q = quit)
zgrep -c "^>" genome.fa.gz               # grep inside a .gz file
gunzip -k genome.fa.gz                   # unzip and keep the .gz (-k)
pigz -p 8 big.fastq                      # parallel gzip, much faster than gzip
bgzip variants.vcf                       # block gzip - required for tabix/samtools indexing


# -----------------------------------------------------------------------------
# 4. FASTA files
# -----------------------------------------------------------------------------
grep -c "^>" genome.fa                   # number of sequences
grep "^>" genome.fa | head               # list headers
grep "^>" genome.fa | sed 's/^>//' | cut -d' ' -f1 > ids.txt   # IDs only

# Length of each sequence (works with multi-line FASTA)
awk '/^>/ {if (id) print id"\t"len; id=substr($1,2); len=0; next}
     {len += length($0)}
     END {print id"\t"len}' genome.fa

# Total number of bases
grep -v "^>" genome.fa | tr -d '\n' | wc -c

# GC content (%)
grep -v "^>" genome.fa | tr -d '\n' | tr 'acgt' 'ACGT' |
  awk '{n=length($0); gc=gsub(/[GC]/,""); printf "GC = %.2f%%\n", gc/n*100}'

# Convert multi-line FASTA to one line per sequence
awk '/^>/ {if (seq) print seq; print; seq=""; next} {seq = seq $0} END {print seq}' in.fa > oneline.fa

# Extract one sequence by name
awk -v id="chr1" '/^>/ {p = ($1 == ">"id)} p' genome.fa > chr1.fa

# Index the genome, then extract any region quickly
samtools faidx genome.fa                       # creates genome.fa.fai (name, length, ...)
cut -f1,2 genome.fa.fai > genome.sizes         # chromosome sizes file
samtools faidx genome.fa chr1:1000-2000        # region (1-based, inclusive)

# Reverse complement a sequence
echo "ATGCGTA" | rev | tr 'ACGTacgt' 'TGCAtgca'


# -----------------------------------------------------------------------------
# 5. FASTQ files
# -----------------------------------------------------------------------------
# Number of reads = lines / 4
echo $(( $(zcat reads.fastq.gz | wc -l) / 4 ))

# Read length distribution (length : count)
zcat reads.fastq.gz | awk 'NR % 4 == 2 {print length($0)}' | sort -n | uniq -c

# Look at only the sequences
zcat reads.fastq.gz | awk 'NR % 4 == 2' | head

# Count reads containing an adapter sequence
zcat reads.fastq.gz | awk 'NR % 4 == 2' | grep -c "AGATCGGAAGAGC"

# FASTQ -> FASTA
zcat reads.fastq.gz | awk 'NR % 4 == 1 {print ">" substr($0, 2)} NR % 4 == 2 {print}' > reads.fa

# Take the first 10,000 reads (40,000 lines) as a quick test set
zcat reads.fastq.gz | head -n 40000 | gzip > test.fastq.gz

# Count reads in every sample
for f in raw_data/*.fastq.gz; do
  echo -e "$(basename "$f")\t$(( $(zcat "$f" | wc -l) / 4 ))"
done > logs/read_counts.tsv


# -----------------------------------------------------------------------------
# 6. seqkit - one fast tool for FASTA/FASTQ tasks
# -----------------------------------------------------------------------------
seqkit stats -a *.fastq.gz                 # reads, bases, min/avg/max length, N50, Q30
seqkit seq -m 50 reads.fq.gz -o long.fq.gz # keep reads >= 50 bp
seqkit grep -f ids.txt genome.fa > subset.fa   # extract sequences by ID list
seqkit sample -p 0.1 -s 11 reads.fq.gz -o sub.fq.gz   # random 10% (seed 11 = reproducible)
seqkit fx2tab -n -l -g genome.fa           # name, length, GC per sequence
seqkit rmdup -s in.fa > dedup.fa           # remove duplicate sequences
seqkit split2 -p 4 big.fq.gz               # split into 4 parts


# -----------------------------------------------------------------------------
# 7. Quality control and trimming
# -----------------------------------------------------------------------------
fastqc -t 8 -o qc/ raw_data/*.fastq.gz     # HTML report per file
multiqc qc/ -o qc/                         # combine all reports into one

# fastp: adapter + quality trimming (auto-detects adapters), with its own report
fastp -i R1.fastq.gz -I R2.fastq.gz \
      -o trimmed/R1.trim.fastq.gz -O trimmed/R2.trim.fastq.gz \
      --detect_adapter_for_pe -q 20 -l 36 -w 8 \
      -h qc/sample_fastp.html -j qc/sample_fastp.json
# -q 20 = quality cutoff, -l 36 = drop reads shorter than 36 bp, -w = threads


# -----------------------------------------------------------------------------
# 8. Loop over paired-end samples
# -----------------------------------------------------------------------------
# For files named SAMPLE_R1.fastq.gz / SAMPLE_R2.fastq.gz
for r1 in raw_data/*_R1.fastq.gz; do
  r2=${r1/_R1/_R2}                          # replace _R1 with _R2
  sample=$(basename "$r1" _R1.fastq.gz)     # strip folder and suffix
  echo "Processing $sample"
  fastp -i "$r1" -I "$r2" \
        -o "trimmed/${sample}_R1.fq.gz" -O "trimmed/${sample}_R2.fq.gz" \
        -h "qc/${sample}.html" -j "qc/${sample}.json" 2> "logs/${sample}_fastp.log"
done

# Run in parallel (GNU parallel): 4 samples at a time
ls raw_data/*_R1.fastq.gz | parallel -j 4 \
  'fastqc -o qc/ {} {= s/_R1/_R2/ =}'


# -----------------------------------------------------------------------------
# 9. Alignment to a reference genome
# -----------------------------------------------------------------------------
# DNA-seq with BWA-MEM
bwa index ref/genome.fa                                  # once per genome
bwa mem -t 8 -R '@RG\tID:S1\tSM:S1\tPL:ILLUMINA' ref/genome.fa \
    trimmed/S1_R1.fq.gz trimmed/S1_R2.fq.gz |
  samtools sort -@ 4 -o aligned/S1.sorted.bam -           # pipe straight to a sorted BAM
samtools index aligned/S1.sorted.bam
# -R adds a read group: GATK and many variant callers require it

# Bowtie2 (short reads, ChIP-seq, ATAC-seq)
bowtie2-build ref/genome.fa ref/genome
bowtie2 -p 8 -x ref/genome -1 R1.fq.gz -2 R2.fq.gz 2> logs/S1_bowtie2.log |
  samtools sort -o aligned/S1.bam -

# RNA-seq: splice-aware aligner (HISAT2; STAR is the other common choice)
hisat2-build ref/genome.fa ref/genome
hisat2 -p 8 -x ref/genome -1 R1.fq.gz -2 R2.fq.gz 2> logs/S1_hisat2.log |
  samtools sort -o aligned/S1.bam -


# -----------------------------------------------------------------------------
# 10. SAM / BAM with samtools
# -----------------------------------------------------------------------------
samtools view -H sample.bam               # header only
samtools view sample.bam | head           # first alignments
samtools view -b -o sample.bam sample.sam # SAM -> BAM
samtools sort -@ 4 -o sorted.bam sample.bam
samtools index sorted.bam                 # creates .bai (needs a sorted BAM)

samtools flagstat sorted.bam              # mapping summary (% mapped, properly paired)
samtools idxstats sorted.bam              # reads per chromosome
samtools stats sorted.bam > logs/stats.txt    # detailed stats (MultiQC can read it)
samtools depth -a sorted.bam | awk '{s+=$3} END {print "mean depth:", s/NR}'
samtools coverage sorted.bam              # coverage per chromosome

# Filtering. Flags: 4 = unmapped, 256 = secondary, 1024 = duplicate, 2048 = supplementary
samtools view -c sorted.bam               # count alignments
samtools view -c -F 4 sorted.bam          # count MAPPED reads (-F = exclude flag)
samtools view -b -q 30 -F 4 sorted.bam > mapq30.bam    # keep MAPQ >= 30
samtools view -b sorted.bam chr1:10000-20000 > region.bam   # region (needs index)
samtools view -b -L targets.bed sorted.bam > on_target.bam   # reads in BED regions

# Mark / remove PCR duplicates
samtools collate -o namecollate.bam sample.bam
samtools fixmate -m namecollate.bam fixmate.bam
samtools sort -o positionsort.bam fixmate.bam
samtools markdup -r positionsort.bam dedup.bam            # -r removes duplicates

# BAM back to FASTQ
samtools fastq -1 R1.fq.gz -2 R2.fq.gz -0 /dev/null -s /dev/null -n sample.bam

# Merge BAMs from several lanes
samtools merge -@ 4 merged.bam lane1.bam lane2.bam


# -----------------------------------------------------------------------------
# 11. Variant calling and VCF files (bcftools)
# -----------------------------------------------------------------------------
bcftools mpileup -Ou -f ref/genome.fa aligned/*.sorted.bam |
  bcftools call -mv -Oz -o variants/calls.vcf.gz          # -m multiallelic, -v variants only
bcftools index variants/calls.vcf.gz      # or: tabix -p vcf calls.vcf.gz

bcftools view -h calls.vcf.gz | tail -n 1               # column header (sample names)
bcftools query -l calls.vcf.gz                          # list samples
bcftools stats calls.vcf.gz > logs/vcf_stats.txt        # summary (MultiQC-compatible)
bcftools view -H calls.vcf.gz | wc -l                   # number of variants
bcftools view -v snps   calls.vcf.gz -Oz -o snps.vcf.gz
bcftools view -v indels calls.vcf.gz -Oz -o indels.vcf.gz
bcftools view -i 'QUAL>30 && INFO/DP>10' calls.vcf.gz -Oz -o filtered.vcf.gz
bcftools view -r chr1:100000-200000 calls.vcf.gz        # region (needs index)
bcftools view -s sample1,sample2 calls.vcf.gz           # subset samples
bcftools query -f '%CHROM\t%POS\t%REF\t%ALT\t%QUAL\n' calls.vcf.gz > variants.tsv   # to a table
bcftools merge a.vcf.gz b.vcf.gz -Oz -o merged.vcf.gz
bcftools norm -f ref/genome.fa -m -any calls.vcf.gz -Oz -o norm.vcf.gz  # split multiallelic, left-align

# Without bcftools: plain text tools work too
zgrep -v "^#" calls.vcf.gz | cut -f1 | sort | uniq -c   # variants per chromosome


# -----------------------------------------------------------------------------
# 12. Genomic intervals: BED files and bedtools
# -----------------------------------------------------------------------------
# BED start is 0-based, end is exclusive: chr1 0 100 = the first 100 bases
sort -k1,1 -k2,2n regions.bed > regions.sorted.bed      # sort by chrom, then start
awk '{s += $3 - $2} END {print s, "bp covered"}' regions.bed
awk '$3 - $2 > 1000' regions.bed                         # intervals longer than 1 kb

bedtools intersect -a peaks.bed -b genes.bed -u          # peaks that overlap a gene
bedtools intersect -a peaks.bed -b genes.bed -v          # peaks that DON'T overlap
bedtools intersect -a peaks.bed -b genes.bed -wa -wb     # report both overlapping records
bedtools merge -i regions.sorted.bed                     # merge overlapping intervals
bedtools closest -a peaks.sorted.bed -b genes.sorted.bed -d   # nearest gene + distance
bedtools slop -i peaks.bed -g genome.sizes -b 500        # extend 500 bp each side
bedtools flank -i genes.bed -g genome.sizes -l 2000 -r 0 -s   # 2 kb upstream (promoters)
bedtools getfasta -fi ref/genome.fa -bed peaks.bed -fo peaks.fa   # sequences of regions
bedtools coverage -a targets.bed -b sample.bam           # read coverage per region
bedtools genomecov -ibam sample.bam -bg > sample.bedGraph     # coverage track
bedtools makewindows -g genome.sizes -w 10000 > windows.bed  # 10 kb windows
bedtools bamtobed -i sample.bam > reads.bed


# -----------------------------------------------------------------------------
# 13. Annotation files: GTF / GFF
# -----------------------------------------------------------------------------
# Columns: seqname source feature start end score strand frame attributes
zcat annotation.gtf.gz | grep -v "^#" | cut -f3 | sort | uniq -c   # feature types
zcat annotation.gtf.gz | awk '$3 == "gene"' | wc -l                # number of genes

# Gene IDs and names from the attribute column
zcat annotation.gtf.gz | awk '$3 == "gene"' |
  grep -o 'gene_id "[^"]*"\|gene_name "[^"]*"' | cut -d'"' -f2 | paste - - | head

# Genes as BED (GTF is 1-based -> subtract 1 from start)
zcat annotation.gtf.gz | awk -F'\t' 'BEGIN{OFS="\t"} $3 == "gene" {
    match($9, /gene_id "[^"]+"/); id = substr($9, RSTART+9, RLENGTH-10);
    print $1, $4-1, $5, id, ".", $7}' > genes.bed

# Find one gene
zcat annotation.gtf.gz | grep -w 'gene_name "TP53"' | awk '$3 == "gene"'


# -----------------------------------------------------------------------------
# 14. RNA-seq quantification
# -----------------------------------------------------------------------------
# Count reads per gene from BAMs (subread package)
featureCounts -T 8 -p --countReadPairs -a ref/annotation.gtf \
  -o counts/gene_counts.txt aligned/*.bam
# -p = paired-end. Column 7 onwards = one column per sample -> DESeq2 / edgeR in R
cut -f1,7- counts/gene_counts.txt | tail -n +2 > counts/count_matrix.tsv

# Alignment-free quantification with Salmon
salmon index -t transcripts.fa -i ref/salmon_index -p 8
salmon quant -i ref/salmon_index -l A -1 R1.fq.gz -2 R2.fq.gz -p 8 \
  --validateMappings -o counts/S1_salmon
# -> counts/S1_salmon/quant.sf ; import into R with tximport


# -----------------------------------------------------------------------------
# 15. Tables: sample sheets, joins and quick summaries
# -----------------------------------------------------------------------------
# Loop over a sample sheet (tab-separated: sample  r1  r2), skipping the header
tail -n +2 samples.tsv | while IFS=$'\t' read -r sample r1 r2; do
  echo "$sample -> $r1 , $r2"
done

# Join two tables on the first column (both must be sorted on it)
join -t $'\t' <(sort -k1,1 a.tsv) <(sort -k1,1 b.tsv) > joined.tsv

# Top 10 most expressed genes in column 2
sort -t $'\t' -k2,2nr counts.tsv | head -n 10

# Mapping rate for every sample from samtools flagstat
for b in aligned/*.bam; do
  echo -e "$(basename "$b" .bam)\t$(samtools flagstat "$b" | grep -m1 'mapped (' | cut -d'(' -f2 | cut -d' ' -f1)"
done


# -----------------------------------------------------------------------------
# 16. Safer pipeline scripts
# -----------------------------------------------------------------------------
# Put these lines at the top of every pipeline script
set -euo pipefail                 # stop on errors, unset variables and failed pipes
THREADS=${THREADS:-8}             # default value that can be overridden: THREADS=16 ./run.sh
REF=ref/genome.fa

# Log everything a step prints, with a time stamp
echo "[$(date '+%F %T')] start alignment" | tee -a logs/pipeline.log

# Skip a step if its output already exists (makes re-runs fast)
[[ -s aligned/S1.sorted.bam ]] || bwa mem -t "$THREADS" "$REF" R1.fq.gz R2.fq.gz | samtools sort -o aligned/S1.sorted.bam -

# Long runs on a remote server: keep going after you disconnect
nohup bash scripts/run_pipeline.sh > logs/run.log 2>&1 &
# or use a terminal multiplexer:  tmux new -s run   (detach Ctrl+B then D; back: tmux attach -t run)


# -----------------------------------------------------------------------------
# 17. HPC clusters (SLURM)
# -----------------------------------------------------------------------------
# Example job script: save as align.sbatch, submit with: sbatch align.sbatch
#   #!/bin/bash
#   #SBATCH --job-name=align
#   #SBATCH --cpus-per-task=8
#   #SBATCH --mem=32G
#   #SBATCH --time=12:00:00
#   #SBATCH --output=logs/%x_%j.out        # %x = job name, %j = job ID
#   #SBATCH --array=1-12                   # one task per sample
#   sample=$(sed -n "${SLURM_ARRAY_TASK_ID}p" samples.txt)
#   module load bwa samtools
#   bwa mem -t "$SLURM_CPUS_PER_TASK" ref/genome.fa "raw_data/${sample}_R1.fq.gz" "raw_data/${sample}_R2.fq.gz" |
#     samtools sort -o "aligned/${sample}.bam" -
squeue -u "$USER"                 # my jobs
scancel 123456                    # cancel a job
sacct -j 123456 --format=JobID,State,Elapsed,MaxRSS   # time and memory used
module avail; module load samtools   # software on clusters that use environment modules


# -----------------------------------------------------------------------------
# 18. Workflow managers (when loops are no longer enough)
# -----------------------------------------------------------------------------
# Snakemake and Nextflow re-run only the steps whose inputs changed, run samples
# in parallel and work on clusters. Ready-made pipelines: nf-core (e.g. nf-core/rnaseq)
#   nextflow run nf-core/rnaseq -profile docker --input samplesheet.csv --genome GRCh38 --outdir results
#   snakemake --cores 8
