# Useful R, Python, SQL, Bash and Git code

My personal collection of the code I use most often for data analysis, organised by topic
and annotated with notes so it works as a quick refresher.

I compiled and organised these notes myself. The R and Python examples come from my study of
two books, *R for Data Science* (Wickham & Grolemund) and *Python for Data Analysis*
(Wes McKinney), and the original code examples are theirs. I wrote the SQL, Bash and Git cheat
sheets as general references.

## Contents

### R (`r/`)
| File | Topics |
|---|---|
| [01_ggplot2_visualization.R](r/01_ggplot2_visualization.R) | aesthetics, facets, geoms, stats, positions, coordinates, labels, annotations, scales, legends, themes, `ggsave` |
| [02_dplyr_data_transformation.R](r/02_dplyr_data_transformation.R) | `filter`, `arrange`, `select`, `mutate`, `summarize`, `group_by`, missing values, counts |
| [03_eda_tidy_and_joins.R](r/03_eda_tidy_and_joins.R) | exploratory data analysis, outliers, covariation plots, `separate`/`unite`, joins |
| [04_strings_stringr.R](r/04_strings_stringr.R) | `str_*` functions, regular expressions, detect/replace/split |
| [05_functions_and_conditions.R](r/05_functions_and_conditions.R) | writing functions, default arguments, `if`/`else` |
| [06_loops_and_purrr.R](r/06_loops_and_purrr.R) | `for` and `while` loops, `purrr::map` family |

### Python (`python/`): Jupyter notebooks

**Book notes** (*Python for Data Analysis*, in chapter order)
| File | Topics |
|---|---|
| [01_python_basics_ch1-3.ipynb](python/01_python_basics_ch1-3.ipynb) | IPython, functions, control flow, tuples, lists, dicts, `datetime`, exceptions |
| [02_numpy_pandas_ch4-6.ipynb](python/02_numpy_pandas_ch4-6.ipynb) | NumPy arrays, pandas `Series` and `DataFrame`, indexing, `drop` |
| [03_cleaning_merging_plotting_ch7-9.ipynb](python/03_cleaning_merging_plotting_ch7-9.ipynb) | missing data, duplicates, `map`, `cut`, dummies, `merge`, matplotlib and pandas plotting |

**Cheat sheets** (one library each, for quick reference)
| File | Topics |
|---|---|
| [04_numpy_cheatsheet.ipynb](python/04_numpy_cheatsheet.ipynb) | creating arrays, dtypes, random numbers, indexing and boolean filtering, broadcasting, statistics, `np.where`, reshaping, combining, sorting/unique, linear algebra, saving/loading |
| [05_pandas_cheatsheet.ipynb](python/05_pandas_cheatsheet.ipynb) | reading/writing files, exploring, selecting (`loc`/`iloc`), filtering, new columns, sorting, missing values, duplicates, dtypes, `.str` and `.dt`, `groupby`, pivot tables, `melt`/`pivot`, `merge`/`concat`, binning, method chaining, common pitfalls |
| [06_plotting_cheatsheet.ipynb](python/06_plotting_cheatsheet.ipynb) | matplotlib (line, scatter, histogram, bar, box, pie, subplots, customising, styles), pandas `.plot()`, seaborn (regplot, histplot, box/violin, heatmap, facets, pairplot), saving figures, choosing a plot |

### SQL (`sql/`)
| File | Topics |
|---|---|
| [sql_cheatsheet.sql](sql/sql_cheatsheet.sql) | `SELECT`/`WHERE`, aggregates, `GROUP BY`/`HAVING`, joins, `CASE`, subqueries and CTEs, window functions, updating data, using SQL from R/Python |

### Bash (`bash/`)
| File | Topics |
|---|---|
| [bash_cheatsheet.sh](bash/bash_cheatsheet.sh) | navigation, files, viewing and searching, CSV processing (`cut`, `sort`, `awk`, `sed`), pipes, variables, conditions, loops, scripts, processes, archives, ssh |
| [bioinformatics_bash_cheatsheet.sh](bash/bioinformatics_bash_cheatsheet.sh) | conda setup, downloading from SRA, FASTA/FASTQ one-liners, seqkit, QC and trimming (FastQC, MultiQC, fastp), alignment (BWA, Bowtie2, HISAT2), samtools, variant calling with bcftools, bedtools, GTF/GFF, RNA-seq counts (featureCounts, Salmon), pipeline scripts, SLURM |

### Git (`git/`)
| File | Topics |
|---|---|
| [git_cheatsheet.md](git/git_cheatsheet.md) | setup, daily workflow, history, branches, undoing changes, stash, remotes, merge conflicts, rebase, `.gitignore`, pull requests |

## How to use

- **R:** open the `.R` files in RStudio and run line by line (`Ctrl+Enter`). You need
  `install.packages(c("tidyverse", "nycflights13", "ggrepel"))`.
- **Python:** open the notebooks in Jupyter or VS Code. You need `numpy`, `pandas`, `matplotlib` and `seaborn`.
- **SQL:** paste the queries into any SQL client. The example tables at the top of the file
  can be created in SQLite, PostgreSQL or DuckDB.
- **Bash / Git:** reference sheets. Copy the command you need into a terminal.

## Contributing

Suggestions and improvements are welcome. Feel free to open an issue or pull request.
