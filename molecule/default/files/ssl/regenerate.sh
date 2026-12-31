#!/bin/sh
# Self-signed certs for wsrep SST/provider SSL in the molecule scenario.
# Non-interactive; 20-year validity so the matrix never trips on expiry.
set -e

openssl genrsa 2048 > ca-key.pem
# Galera admin CA
openssl req -new -x509 -nodes -days 7300 -key ca-key.pem -out ca-cert.pem \
  -subj "/C=US/ST=Some-State/O=Galera Test CA/CN=Galera Test CA"
# Galera server
openssl req -newkey rsa:2048 -days 7300 -nodes -keyout server-key.pem -out server-req.pem \
  -subj "/C=US/ST=Some-State/O=Galera Test Server/CN=Galera Test Server"
openssl rsa -in server-key.pem -out server-key.pem 2>/dev/null
openssl x509 -req -in server-req.pem -days 7300 -CA ca-cert.pem -CAkey ca-key.pem \
  -set_serial 01 -out server-cert.pem
# Galera client
openssl req -newkey rsa:2048 -days 7300 -nodes -keyout client-key.pem -out client-req.pem \
  -subj "/C=US/ST=Some-State/O=Galera Test Client/CN=Galera Test Client"
openssl rsa -in client-key.pem -out client-key.pem 2>/dev/null
openssl x509 -req -in client-req.pem -days 7300 -CA ca-cert.pem -CAkey ca-key.pem \
  -set_serial 01 -out client-cert.pem
openssl verify -CAfile ca-cert.pem server-cert.pem client-cert.pem
