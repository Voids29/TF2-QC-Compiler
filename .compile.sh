#!/bin/dash

wd="$1"
srcdir="$2"
outdir="$3"
out_studiomdl="$WINTF2DIR/tf/models"
tmp_qclist="$wd/._TMP_qclist"

[ -z "$wd" ] && echo "err: no working dir given" && exit 1
[ -z "$srcdir" ] && echo "err: no source dir given" && exit 1
[ ! -d "$srcdir" ] && echo "err: source dir '$srcdir' not found" && exit 1
[ -z "$outdir" ] && echo "err: no output dir given" && exit 1

i="0"
n="$(find "$srcdir" -name "*.qc" | wc -l)"

[ "$n" -eq 0 ] && echo "err: no .qc files found in source dir '$srcdir'" && exit 1

rm -r "$out_studiomdl" 2>/dev/null || true

# Store list of .qc files in a temporary file
find "$srcdir" -name "*.qc" > "$tmp_qclist"

#Doktor! Are you sure that this will work!?
#Ha ha, I have no idea!!
F=0
while IFS= read -r line; do
    F=$((F+1))
    [ $F -gt 20 ] && wait && F=0

    printf '%d/%d: ' "$((i+=1))" "$n"
    ./.studiomdl.sh "$line"&
done < "$tmp_qclist"
#make sure that everything is done
wait

# Clean up temporary file
rm -f "$tmp_qclist"

[ -d "$outdir" ] && rm -r "$outdir"
mkdir -p "$outdir"
mv "$out_studiomdl" "$outdir"