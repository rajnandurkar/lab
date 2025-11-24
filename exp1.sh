#!/bin/bash
set -e
run() {
    # --- ANSI Color/Style Codes ---
    BOLD_GREEN='\033[1;32m'
    BOLD_BLUE='\033[1;34m'
    NC='\033[0m' # No Color (reset)
    
    # Get the current directory, replacing the home path with ~
    CURRENT_DIR=$(pwd | sed "s|^$HOME|~|")
    
    # Construct the bold prompt. The ${NC} resets color/style before the '$'.
    PROMPT="${BOLD_GREEN}parallels@debian-gnu-linux-12-6:${BOLD_BLUE}${CURRENT_DIR}${NC}$ "
    
    # Print the prompt, followed by the command (which will be plain)
    echo -e "\n${PROMPT}$@"
    
    # Execute the command
    eval "$@"
}
run 'mkdir -p crypto_lab'
run 'cd crypto_lab'
run 'echo "This is a secret message for all the tasks." > plaintext.txt'
run 'openssl enc -aes-256-cbc -pbkdf2 -salt -in plaintext.txt -out encrypted.bin -pass pass:mysecretpassword'
run 'openssl enc -aes-256-cbc -pbkdf2 -d -in encrypted.bin -out decrypted.txt -pass pass:mysecretpassword'
run 'diff plaintext.txt decrypted.txt'
run 'openssl genrsa -out rsa_private.pem 2048'
run 'openssl rsa -in rsa_private.pem -pubout -out rsa_public.pem'
run 'openssl rsautl -encrypt -pubin -inkey rsa_public.pem -in plaintext.txt -out rsa_encrypted.bin'
run 'openssl rsautl -decrypt -inkey rsa_private.pem -in rsa_encrypted.bin -out rsa_decrypted.txt'
run 'diff plaintext.txt rsa_decrypted.txt'
run 'openssl dgst -sha256 -sign rsa_private.pem -out signature.bin plaintext.txt'
run 'openssl dgst -sha256 -verify rsa_public.pem -signature signature.bin plaintext.txt'
run 'echo "This is a tampered message." > tampered.txt'
run 'openssl dgst -sha256 -verify rsa_public.pem -signature signature.bin tampered.txt"'
run 'openssl req -new -x509 -key rsa_private.pem -out self_signed_cert.pem -days 365 -subj "/C=US/ST=California/L=MyLab/O=Dev/CN=example.com"'
run 'openssl x509 -in self_signed_cert.pem -text -noout'
run 'cd ..'
run 'rm -rf crypto_lab'