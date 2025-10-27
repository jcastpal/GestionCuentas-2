#!/bin/bash

# compile.sh
# Script to compile the COBOL-PostgreSQL application.
#
# Prerequisites:
# 1. GCC compiler (gcc)
# 2. GnuCOBOL compiler (cobc)
# 3. PostgreSQL development libraries (libpq-dev or postgresql-devel)

# Stop on first error
set -e

echo "Compiling C bridge (db_bridge.c)..."
gcc -c db_bridge.c -o db_bridge.o -I/mingw64/include

echo "Compiling COBOL program (ACCOUNT.CBL)..."
cobc -c -free ACCOUNT.CBL -o ACCOUNT.o

echo "Linking object files into executable 'account_manager'..."
cobc -x -o account_manager ACCOUNT.o db_bridge.o -lpq

echo "Build successful!"
echo "Run the application with: ./account_manager"
