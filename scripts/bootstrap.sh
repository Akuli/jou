#!/usr/bin/env bash
#
# The Jou compiler is written in Jou, but it doesn't help you very much if you
# have nothing that can compile or run Jou code. That's why this script exists.
#
# See the bootstrapping section in README.md for details.
#
# If you just want to setup a Jou development environment, you probably don't
# need to run this script manually, because `make` runs it as needed.

set -e -o pipefail

# Adding commits to this list
# ***************************
#
# Add the commit hash of the latest release to the end of the list if
# jou_bootstrap doesn't support some feature that you want to use in the Jou
# compiler or other things that are compiled with jou_bootstrap.
#
# Comment the release number (also known as Git tag) next to the commit hash.
#
#
# Removing commits from this list
# *******************************
#
# Over time, as the list grows, bootstrapping becomes slower.
#
# Usually you want to delete the first commit (or the first few commits) from
# this list, not the last commit.
#
# Before deleting a commit, make sure that bootstrap_transpiler_numbered_commit
# and windows_setup.sh don't use it.
#
# How to change windows_setup.sh to use a newer commit:
#
#   1.  Replace the hard-coded Jou version and commit hash everywhere in
#       windows_setup.sh, including in the download URL.
#
#   2.  Update the hard-coded SHA-256 hash in windows_setup.sh by downloading
#       and hashing the file locally. Use e.g. `curl -L ... | sha256sum`,
#       because GitHub serves the file through a HTTP redirect. If you're not
#       on Windows, don't try to run the script to test it. The CI takes care
#       of that.
#
#   3.  Update the comment with "<--" that shows which version windows_setup.sh
#       is using.
numbered_commits=(
    # The numbering does not start from 0 for historical reasons. Commit 001
    # was just before the original compiler written in C was deleted.
    033_7158693938398b9cb90f6a8acccd08d975120a6e  # release 2026-11-04-1100
    034_d96cc8079855654e08d69265a3130e23dcc704fb  # release 2026-11-05-1100
    035_ab49508bdb65f119f9c944dbdbd886cd6d623fee  # release 2026-11-06-1100
    036_6640b75bffcbe851ce9a2556b03966e18fbaa1c4  # release 2026-11-07-1000
    037_256f49d53649596d9e9d9f7ce3ce7f6de803a95e  # release 2026-11-08-1100
    038_220765a93fee927c790fc79b304590e6fa9f1d71  # release 2026-11-09-1200
    039_2bf8c42cebaef1790d9b436a3b8bd7e758832916  # release 2026-11-10-1200
    040_8bd47762b082ef6e6e0604b2c29f13de31b51909  # release 2026-11-13-1100
    041_8901773fd0e914a3056f21effb0dd5b103cafcb4  # release 2026-11-15-1100
    042_e5a0777dca4f9909aab7d26afd875b6b2b3a4a68  # release 2026-11-21-1200
    043_49465acf9afc14a402b2d155993d3a80b75e1ee3  # release 2026-11-23-1300
    044_7f6ac17d5f3dff96cb3e263fa216c34b7e8cb905  # release 2026-11-26-1300
    045_7bc35a9e5192df7e41082211900e0ba68a03edd3  # release 2026-11-29-1300
    046_e52436bf863b47ae01d6cac833171a4ec4823ab8  # release 2026-12-03-0300
    047_925bcca9791d5ba8c26de2ea2ad0339953074d78  # release 2026-12-17-1000
    048_6267288945d0402f4e9016766fddcf76e0eafea6  # <-- "./windows_setup.sh --small" starts from here! release 2026-12-20-1000
)

# This should be an item of the above list according to what
# scripts/bootstrap_transpiler.py supports.
#
# Updating this:
#
#   1.  Before you begin, compute a hash (e.g. SHA-256) of `jou_bootstrap`.
#
#   2.  Change this to point at the next commit in numbered_commits. Experience
#       has shown that it's a very good idea to go one commit at a time! If you
#       don't, the bootstrapping can fail for multiple reasons, and it's easy
#       enough to get confused with just one reason for failure.
#
#   3.  Delete tmp/bootstrap_cache and `jou_bootstrap`. Run `make`. Fix any
#       errors you get until `make` succeeds.
#
#   4.  Verify that the hash of `jou_bootstrap` didn't change. This means that
#       there's no need to test anything, because the bootstrapping still
#       produces the exactly same binary.
bootstrap_transpiler_numbered_commit=033_7158693938398b9cb90f6a8acccd08d975120a6e

if [[ "${OS:=$(uname)}" =~ Windows ]]; then
    source activate
    exe_suffix=".exe"
else
    exe_suffix=""
fi

CYAN="\x1b[36m"
YELLOW="\x1b[33m"
RED="\x1b[31m"
RESET="\x1b[0m"

# On windows, you get a linker error if you try to compile LLVM code without these files.
#
# The same list of files is in:
#   - .github/workflows/windows.yml
#   - compiler/llvm.jou
windows_llvm_files=(
    mingw64/lib/libLLVMCore.dll.a
    mingw64/lib/libLLVMX86CodeGen.dll.a
    mingw64/lib/libLLVMAnalysis.dll.a
    mingw64/lib/libLLVMTarget.dll.a
    mingw64/lib/libLLVMPasses.dll.a
    mingw64/lib/libLLVMSupport.dll.a
    mingw64/lib/libLLVMLinker.dll.a
    mingw64/lib/libLTO.dll.a
    mingw64/lib/libLLVMX86AsmParser.dll.a
    mingw64/lib/libLLVMX86Info.dll.a
    mingw64/lib/libLLVMX86Desc.dll.a
    mingw64/lib/libLLVMBitReader.dll.a
    mingw64/lib/libLLVMBitWriter.dll.a
)

function transpile_with_python_and_compile() {
    echo -e "${CYAN}$0: Let's use Python to convert a Jou compiler to C code.${RESET} "
    echo -n "Finding Python... "
    if [[ "${OS:=$(uname)}" =~ Windows ]]; then
        # Avoid the "python.exe" launcher that opens app store for installing python.
        python=$(command -v py python | grep -v Microsoft/WindowsApps | head -1 || true)
    else
        python=$(command -v python3 python python3.{10..20} | head -1 || true)
    fi
    echo "$python"

    if ! [[ "$("$python" --version || true)" =~ ^Python\ 3 ]]; then
        echo -e "${RED}Error: Python not found. Please install it.${RESET}" >&2
        echo "Also, please create an issue on GitHub if you can't get this to work." >&2
        exit 1
    fi

    echo -n "Finding clang... "
    if [[ "${OS:=$(uname)}" =~ Windows ]]; then
        clang="$PWD/mingw64/bin/clang.exe"
    else
        clang="$(grep '^const JOU_CLANG_PATH:' config.jou | cut -d'"' -f2)"
    fi
    echo "$clang"

    if ! [ -f "$clang" ]; then
        echo -e "${RED}Error: clang not found.${RESET}" >&2
        echo "Please create an issue on GitHub if you can't get this to work." >&2
        exit 1
    fi

    local folder=tmp/bootstrap_cache/$bootstrap_transpiler_numbered_commit
    local number=${bootstrap_transpiler_numbered_commit%%_*}
    local commit=${bootstrap_transpiler_numbered_commit#*_}

    echo "Checking out commit $number into $folder"
    rm -rf $folder
    mkdir -p $folder
    git archive --format=tar $commit | (cd $folder && tar xf -)
    cp -v config.jou $folder || true

    if [[ "$OS" =~ Windows ]]; then
        echo "Copying LLVM files..."
        mkdir -p $folder/mingw64/lib
        cp -v ${windows_llvm_files[@]} $folder/mingw64/lib/
    fi

    (
        cd $folder

        echo "Converting Jou code to C..."
        local n
        n=$(getconf _NPROCESSORS_ONLN)
        "$python" ../../../scripts/bootstrap_transpiler.py --split $n compiler/main.jou > compiler.c

        echo "Compiling C code... ($n parallel processes)"
        local i
        target=$(grep JOU_TARGET config.jou | awk -F '"' '{ if ($2) print "-target " $2}' || true)
        for i in $(seq 1 $n); do
            # TODO: -w silences all warnings. We might not want that in the future.
            #
            # TODO: On windows, this needs at least -O2 because the C code is so
            #       bad it overflows the stack if optimizer doesn't reduce stack
            #       usage!!! Instead emit better C code? Or at least handle union
            #       members, or don't create so many local variables? Last time it
            #       failed on creating an AstExpression on stack with all the
            #       different kinds of expressions as struct members instead of
            #       union members...
            #
            #       UPDATE: We hit the Windows stack limit again... and I just
            #       bumped it to 16M instead of the default 1M. Maybe some day I
            #       will clean this up :)
            $clang -w -O2 $target -c compiler.c -o compiler$i.o -DSPLIT$i &
        done

        # Unlike a plain "wait", this loop doesn't ignore failures inside individual jobs.
        for i in $(seq 1 $n); do wait -n; done

        echo "Linking C code..."
        if [[ "$OS" =~ Windows ]]; then
            # TODO: stack size is a hack... see above
            $clang compiler*.o -o jou_from_c.exe -pthread -Wl,--stack,16777216 ${windows_llvm_files[@]}
        else
            $clang compiler*.o -o jou_from_c -pthread $(grep ^link config.jou | cut -d'"' -f2)
        fi

        # Transpiling produces a broken Jou compiler for some reason. I don't
        # know why. But if I recompile once more, it fixes itself.
        echo "Compiling the same Jou code again with the compiler we just made..."
        if [[ "$OS" =~ Windows ]]; then
            # Use correct path to mingw64. This used to copy the mingw64 folder,
            # but it was slow and wasted disk space. Afaik symlinks aren't really a
            # thing on windows.
            JOU_MINGW_DIR=../../../mingw64 ./jou_from_c.exe -o jou.exe compiler/main.jou
        else
            ./jou_from_c -o jou compiler/main.jou
        fi
    )
}

function compile_next_jou_compiler() {
    local previous_numbered_commit=$1
    local numbered_commit=$2

    local previous_folder=tmp/bootstrap_cache/$previous_numbered_commit
    local previous_number=${previous_numbered_commit%%_*}

    local folder=tmp/bootstrap_cache/$numbered_commit
    local number=${numbered_commit%%_*}
    local commit=${numbered_commit#*_}

    echo -e "${CYAN}$0: Using the previous Jou compiler to compile the next Jou compiler.${RESET} ($previous_number --> $number)"

    echo "Checking out commit $number into $folder"
    rm -rf $folder
    mkdir -p $folder
    git archive --format=tar $commit | (cd $folder && tar xf -)
    cp -v config.jou $folder || true

    echo "Copying previous executable..."
    cp -v $previous_folder/jou$exe_suffix $folder/jou_bootstrap$exe_suffix

    if [[ "$OS" =~ Windows ]]; then
        echo "Copying LLVM files..."
        mkdir -p $folder/mingw64/lib
        cp ${windows_llvm_files[@]} $folder/mingw64/lib/
    fi

    (
        cd $folder

        echo "Deleting version check..."
        sed -i -e "/Found unsupported LLVM version/d" Makefile.*

        echo "Compiling Jou compiler with the previous Jou compiler..."
        # We don't do this with make, because it might decide to build
        # jou_bootstrap(.exe) for whatever reason, and we don't want bootstrap
        # inside bootstrap.
        if [[ "$OS" =~ Windows ]]; then
            # Use correct path to mingw64. This used to copy the mingw64 folder,
            # but it was slow and wasted disk space. Afaik symlinks aren't really a
            # thing on windows.
            JOU_MINGW_DIR=../../../mingw64 ./jou_bootstrap.exe -o jou.exe compiler/main.jou
        else
            ./jou_bootstrap -o jou compiler/main.jou
        fi
    )
}

# Figure out how far back in history we need to go.
# If nothing exists, use the bootstrap transpiler script.
numbered_commit=
for (( i = ${#numbered_commits[@]}-1 ; i >= 0 ; i-- )) ; do
    if [ -f tmp/bootstrap_cache/${numbered_commits[i]}/jou$exe_suffix ]; then
        numbered_commit=${numbered_commits[i]}
        echo -e "${CYAN}$0: Found a previously built executable for commit ${numbered_commit%%_*} (${numbered_commit#*_}).${RESET}"
        echo "Delete tmp/bootstrap_cache/${numbered_commit} if you want to build it again."
        break
    fi
done

if [ -z "$numbered_commit" ]; then
    transpile_with_python_and_compile
    numbered_commit=$bootstrap_transpiler_numbered_commit
fi

while true; do
    previous_numbered_commit=$numbered_commit

    # Find next commit
    for (( i = 0 ; i < ${#numbered_commits[@]} ; i++ )) ; do
        if [ ${numbered_commits[i]} == $numbered_commit ]; then
            numbered_commit=${numbered_commits[i+1]}
            break
        fi
    done
    if [ -z "$numbered_commit" ]; then
        # Reached end of list
        break
    fi

    echo -ne "${YELLOW}[$((i+1))/$(( ${#numbered_commits[@]} - 1))]${RESET} "
    compile_next_jou_compiler $previous_numbered_commit $numbered_commit
done

echo -e "${CYAN}$0: Copying the bootstrapped executable...${RESET}"
cp -v tmp/bootstrap_cache/$previous_numbered_commit/jou$exe_suffix ./jou_bootstrap$exe_suffix
echo -e "${CYAN}$0: Done!${RESET}"
