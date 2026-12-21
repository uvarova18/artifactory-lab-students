#!/usr/bin/env bash
# upload.sh — публикация готового архива в Artifactory
# ВПИШИТЕ свой пароль администратора:
PASSWORD="4467844Ira"
VERSION="1.0.0"

curl -u admin:$PASSWORD -T myapp-$VERSION.tar.gz \
  http://localhost:8081/artifactory/myapp-local/myapp/$VERSION/myapp-$VERSION.tar.gz
