#!/usr/bin/env bash
# =============================================================================
# Bash cheat sheet - everyday terminal commands for data work
# This file is meant to be READ, not run top to bottom.
# Copy the line you need into your terminal.
# =============================================================================
#
# Getting help:  man ls     ls --help     tldr ls (if installed)
# Shortcuts:     Tab = autocomplete   Up = previous command   Ctrl+R = search history
#                Ctrl+C = stop the running command   Ctrl+L = clear screen
#                Ctrl+A / Ctrl+E = jump to start / end of the line
#                !!  = repeat last command     sudo !!  = repeat it with sudo


# -----------------------------------------------------------------------------
# 1. Navigation
# -----------------------------------------------------------------------------
pwd                     # print working directory (where am I?)
ls                      # list files
ls -lah                 # long format, all (hidden too), human-readable sizes
cd projects             # go into a folder
cd ..                   # go up one level
cd ~                    # go home   (also just: cd)
cd -                    # go back to the previous folder
tree -L 2               # folder structure, 2 levels deep (if installed)


# -----------------------------------------------------------------------------
# 2. Files and folders
# -----------------------------------------------------------------------------
mkdir data                    # create a folder
mkdir -p data/raw/2024        # create nested folders at once
touch notes.txt               # create an empty file (or update its timestamp)
cp file.csv backup.csv        # copy
cp -r data/ data_backup/      # copy a folder (-r = recursive)
mv old.csv new.csv            # rename
mv file.csv data/             # move
rm file.csv                   # delete (NO recycle bin!)
rm -r old_folder/             # delete a folder and everything inside
rm -i *.csv                   # ask before each delete - safer
ln -s /long/path/data data    # shortcut (symbolic link)


# -----------------------------------------------------------------------------
# 3. Viewing files
# -----------------------------------------------------------------------------
cat file.txt                  # print the whole file
less big_file.csv             # scroll through (q = quit, /word = search)
head file.csv                 # first 10 lines
head -n 5 file.csv            # first 5 lines
tail -n 20 file.log           # last 20 lines
tail -f app.log               # follow a file as it grows (Ctrl+C to stop)
wc -l file.csv                # count lines (rows + header)
du -sh data/                  # size of a folder
df -h                         # free disk space


# -----------------------------------------------------------------------------
# 4. Searching
# -----------------------------------------------------------------------------
grep "error" app.log                  # lines containing "error"
grep -i "error" app.log               # case-insensitive
grep -r "library(dplyr)" .            # search recursively in all files
grep -n "TODO" script.R               # show line numbers
grep -v "^#" script.sh                # lines NOT starting with #
grep -c "Cairo" customers.csv         # count matching lines

find . -name "*.csv"                  # find files by name
find . -name "*.tmp" -delete          # find and delete
find . -type f -size +100M            # files larger than 100 MB
find . -mtime -7                      # modified in the last 7 days


# -----------------------------------------------------------------------------
# 5. Text / CSV processing
# -----------------------------------------------------------------------------
cut -d',' -f1,3 data.csv              # columns 1 and 3 of a CSV
sort names.txt                        # sort lines
sort -t',' -k2 -n data.csv            # sort CSV by column 2, numerically
sort names.txt | uniq                 # unique lines (uniq needs sorted input)
sort names.txt | uniq -c | sort -nr   # count each value, most frequent first
tr 'a-z' 'A-Z' < file.txt             # translate characters (to upper case)
sed 's/old/new/g' file.txt            # replace text (prints result)
sed -i 's/old/new/g' file.txt         # replace text IN the file
awk -F',' '{print $2}' data.csv       # print column 2
awk -F',' '$3 > 100' data.csv         # rows where column 3 > 100
awk -F',' '{s += $3} END {print s}' data.csv   # sum of column 3
paste a.txt b.txt                     # join files side by side
diff old.csv new.csv                  # show differences


# -----------------------------------------------------------------------------
# 6. Pipes and redirection
# -----------------------------------------------------------------------------
# |   send output of one command into the next
# >   write output to a file (OVERWRITES)
# >>  append output to a file
# 2>  redirect errors     &>  redirect output AND errors
# <   read input from a file
ls -l | grep ".csv"                   # pipe
echo "hello" > out.txt                # overwrite
echo "again" >> out.txt               # append
python script.py > log.txt 2>&1       # output and errors into one file
command 2> /dev/null                  # throw away errors
tail -n +2 data.csv > no_header.csv   # drop the header row
cat part1.csv part2.csv > all.csv     # combine files


# -----------------------------------------------------------------------------
# 7. Variables, quoting and command substitution
# -----------------------------------------------------------------------------
name="Data"                           # NO spaces around =
echo "Hello $name"                    # double quotes expand variables
echo 'Hello $name'                    # single quotes do NOT
today=$(date +%Y-%m-%d)               # store the output of a command
echo "Backup_${today}.zip"            # ${} separates the name from following text
n_files=$(ls | wc -l)
echo $((5 + 3 * 2))                   # integer arithmetic
export API_URL="https://example.com"  # make a variable visible to child programs
echo $HOME $USER $PATH                # built-in environment variables


# -----------------------------------------------------------------------------
# 8. Conditions
# -----------------------------------------------------------------------------
# Spaces inside [[ ]] are required!
if [[ -f "data.csv" ]]; then          # -f file exists, -d folder exists, -z empty string
  echo "file exists"
elif [[ -d "data" ]]; then
  echo "folder exists"
else
  echo "nothing found"
fi

# Numbers: -eq -ne -lt -le -gt -ge      Strings: == !=
count=5
if [[ $count -gt 3 && "$name" == "Data" ]]; then
  echo "both true"
fi

# Run the second command only if the first succeeds (&&) / fails (||)
mkdir results && echo "created"
cd missing_folder || echo "could not cd"


# -----------------------------------------------------------------------------
# 9. Loops
# -----------------------------------------------------------------------------
for f in *.csv; do                    # loop over files
  echo "Processing $f"
  wc -l "$f"                          # always quote "$f" - handles spaces in names
done

for i in {1..5}; do                   # numbers 1 to 5
  echo "Run $i"
done

for f in *.txt; do                    # batch rename .txt -> .md
  mv "$f" "${f%.txt}.md"              # ${f%.txt} removes the ending ".txt"
done

while read -r line; do                # read a file line by line
  echo "Line: $line"
done < names.txt


# -----------------------------------------------------------------------------
# 10. Functions and scripts
# -----------------------------------------------------------------------------
greet() {
  local person="$1"                   # $1, $2 ... = arguments, $@ = all, $# = how many
  echo "Hello, $person"
}
greet "Sara"

# A script file starts with:  #!/usr/bin/env bash
# Make it executable and run it:
#   chmod +x myscript.sh
#   ./myscript.sh arg1 arg2
# Safer scripts: put this at the top -> stop on errors, unset variables, pipe failures
#   set -euo pipefail
# $? holds the exit code of the last command (0 = success)


# -----------------------------------------------------------------------------
# 11. Permissions
# -----------------------------------------------------------------------------
ls -l                                 # -rwxr-xr-- = owner / group / others (read write execute)
chmod +x script.sh                    # make executable
chmod 644 file.txt                    # rw-r--r--
chmod 755 script.sh                   # rwxr-xr-x
sudo command                          # run as administrator (be careful!)


# -----------------------------------------------------------------------------
# 12. Processes and system
# -----------------------------------------------------------------------------
top                                   # live CPU/memory (htop is nicer, q = quit)
ps aux | grep python                  # find running python processes
kill 12345                            # stop process by ID (kill -9 forces it)
long_job.sh &                         # run in the background
jobs                                  # list background jobs;  fg = bring back
nohup python train.py > train.log 2>&1 &   # keeps running after you log out
which python                          # where is this program?
history | grep git                    # search your past commands
alias ll='ls -lah'                    # shortcut (add to ~/.bashrc to keep it)
source ~/.bashrc                      # reload config after editing


# -----------------------------------------------------------------------------
# 13. Archives, downloads and remote machines
# -----------------------------------------------------------------------------
tar -czvf archive.tar.gz folder/      # compress  (c = create, z = gzip, v = verbose, f = file)
tar -xzvf archive.tar.gz              # extract   (x = extract)
zip -r archive.zip folder/
unzip archive.zip
curl -O https://example.com/data.csv          # download a file
wget https://example.com/data.csv             # same, with wget
ssh user@server.com                           # log in to a remote machine
scp data.csv user@server.com:/home/user/      # copy a file to it
rsync -avz data/ user@server.com:/backup/     # sync folders (only copies changes)


# -----------------------------------------------------------------------------
# 14. Data-science helpers
# -----------------------------------------------------------------------------
python -m venv .venv && source .venv/bin/activate   # Python virtual environment
pip install -r requirements.txt
jupyter lab                                         # start Jupyter
Rscript analysis.R                                  # run an R script from the terminal
head -n 1 data.csv | tr ',' '\n' | nl               # list CSV column names with numbers
column -s, -t < data.csv | less -S                  # view a CSV as an aligned table
