# convert file encoding to UTF-8

# Get optional directory argument (first argument is directory, default is current directory)
search_dir="${1:-.}"
echo "[INFO] Search directory: $search_dir"

echo "[INFO] Start encoding conversion script"

# Convert all files in the file list from specified encoding to UTF-8
convert_encoding() {
  local filelist="$1"      # file list
  local from_encoding="$2" # source encoding
  echo "[INFO] Start converting file list: $filelist, source encoding: $from_encoding"
  local count=0
  while IFS= read -r f; do
    echo "[INFO] Converting file: $f"
    iconv -f "$from_encoding" -t UTF-8 "$f" > "$f.utf8" && mv "$f.utf8" "$f"
    count=$((count+1))
  done < "$filelist"
  echo "[INFO] Conversion finished, processed $count files."
}

# Find files of specified encoding type and save results to specified file
find_files_by_encoding() {
  local match_string="$1"   # string to match in file command output
  local output_file="$2"    # file to save results
  echo "[INFO] Finding files with encoding type '$match_string'..."
  find "$search_dir" \( -name "*.txt" -o -name "*.cue" \) -type f -print0 | xargs -0 file | grep "$match_string" | awk -F: '{print $1}' | tee "$output_file"
  local found=$(wc -l < "$output_file")
  echo "[INFO] Found $found files, results saved to $output_file"
}

# Find and convert non-ISO encoded files (usually GB18030)
echo "[INFO] Finding and converting non-ISO encoded files (GB18030)"
find_files_by_encoding "Non-ISO extended-ASCII text" to_work
convert_encoding to_work GB18030

# Find and convert ISO-8859 encoded files (usually GB2312)
echo "[INFO] Finding and converting ISO-8859 encoded files (GB2312)"
find_files_by_encoding "ISO-8859 text" to_work
convert_encoding to_work GB18030

# All done
echo "[INFO] All done!"