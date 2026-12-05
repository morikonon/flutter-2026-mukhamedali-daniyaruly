#!/bin/sh
# Пусто на выходе = слои целы.
grep -rl "package:http" lib | grep -v -e core/api -e _repository.dart
grep -rl "package:flutter/material" lib | grep -e _model.dart -e _repository.dart -e core/api
grep -rln "fromEnvironment" lib | grep -v core/env.dart
grep -rln "Http[A-Za-z]*Repository(" lib | grep -v -e lib/main.dart -e /http_
find lib -name utils.dart
exit 0
