#!/bin/sh
# Печатает нарушения слоёв; пустой вывод = всё чисто.
grep -rl "package:http" lib/ | grep -v -e core/api/ -e _repository.dart
grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api/
grep -rln "fromEnvironment" lib/ | grep -v core/env.dart
grep -rn "catch (e) {}" lib/
grep -rn "print(" lib/ | grep -v debugPrint
grep -rln "Http[A-Za-z]*Repository(" lib/ | grep -v -e /main.dart -e /http_
find lib -name "utils.dart"
exit 0
