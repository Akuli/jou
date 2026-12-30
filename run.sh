#!/bin/bash
set -e
rm -rf jou_compiled/
time jou a.jou
grep 'SIZE: int = 250' a.jou
cp -v a.jou b.jou
sed -i s/'SIZE: int = 250$'/'SIZE: int = 500'/ b.jou
rm -rf jou_compiled
time jou b.jou
