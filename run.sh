#!/bin/bash
set -e
rm -rf jou_compiled/
time jou a.jou
grep 'SIZE: int = 400' a.jou
cp -v a.jou b.jou
sed -i s/'SIZE: int = 400$'/'SIZE: int = 800'/ b.jou
rm -rf jou_compiled
time jou b.jou
