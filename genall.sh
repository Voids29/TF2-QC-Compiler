#!/bin/dash

# Check for WINTF2DIR in .TF2directory.txt or environment variable
if [ -f "./.TF2directory.txt" ]; then
    WINTF2DIR=$(cat "./.TF2directory.txt")
fi

if [ -z "$WINTF2DIR" ]; then
    printf "Enter the path for TF2DIR ('steamlibrary/common/Team Fortress 2'):"
    read -r wintf2dir
    # Remove trailing slashes from input
    wintf2dir="${wintf2dir%"${wintf2dir##*[!/]}"}"
    # Validate the input is not empty and is a directory
    if [ -z "$wintf2dir" ] || [ ! -d "$wintf2dir" ]; then
        echo "err: Invalid or empty directory path for TF2DIR"
        exit 1
    fi
    # Store WINTF2DIR in file
    echo "$wintf2dir" > "./.TF2directory.txt"
    # Export the variable
    export WINTF2DIR="$wintf2dir"
else
    # Remove trailing slashes from existing WINTF2DIR
    WINTF2DIR="${WINTF2DIR%"${WINTF2DIR##*[!/]}"}"
    # Validate existing WINTF2DIR
    if [ ! -d "$WINTF2DIR" ]; then
        echo "err: WINTF2DIR ($WINTF2DIR) is not a valid directory"
        exit 1
    fi
    # Store WINTF2DIR in file if not already stored
    if [ ! -f "./.TF2directory.txt" ] || [ "$(cat "./.TF2directory.txt")" != "$WINTF2DIR" ]; then
        echo "$WINTF2DIR" > "./.TF2directory.txt"
    fi
    # Export the cleaned WINTF2DIR
    export WINTF2DIR
fi

# Set working directory to the current directory where the script is running
wd="$(pwd)"
wd="${wd%"${wd##*[!/]}"}"

if [ ! -d "$wd" ]; then
    echo "err: Working directory ($wd) does not exist"
    exit 1
fi
# Check for source directory in .sourceDirectory.txt
if [ ! -f "./.sourceDirectory.txt" ]; then
    printf "Enter the path for the source directory (containing .qc files): "
    read -r srcdir
    # Remove trailing slashes from input
    srcdir="${srcdir%"${srcdir##*[!/]}"}"
    # Validate the input is not empty and is a directory
    if [ -z "$srcdir" ] || [ ! -d "$srcdir" ]; then
        echo "err: Invalid or empty source directory path"
        exit 1
    fi
    # Store source directory in file
    echo "$srcdir" > "./.sourceDirectory.txt"
else
    srcdir=$(cat "./.sourceDirectory.txt")
    # Remove trailing slashes
    srcdir="${srcdir%"${srcdir##*[!/]}"}"
fi

# Validate source directory exists
if [ ! -d "$srcdir" ]; then
    echo "err: Source directory ($srcdir) does not exist"
    exit 1
fi

# Check for output directory in .outputDirectory.txt
if [ ! -f "./.outputDirectory.txt" ]; then
    printf "Enter the path for the output directory (for compiled files): "
    read -r outdir
    # Remove trailing slashes from input
    outdir="${outdir%"${outdir##*[!/]}"}"
    # Validate the input is not empty
    if [ -z "$outdir" ]; then
        echo "err: Invalid or empty output directory path"
        exit 1
    fi
    # Store output directory in file
    echo "$outdir" > "./.outputDirectory.txt"
else
    outdir=$(cat "./.outputDirectory.txt")
    # Remove trailing slashes
    outdir="${outdir%"${outdir##*[!/]}"}"
fi

# Run scripts for working directory
"$wd/.compile.sh" "$wd" "$srcdir" "$outdir" > _genall_log.txt || exit 1