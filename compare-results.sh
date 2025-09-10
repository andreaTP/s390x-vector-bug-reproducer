#!/bin/bash

# Compare vector behavior between x86_64 and s390x architectures
# Shows the lane reversal bug on s390x

echo "=========================================="
echo "s390x Vector Lane Reversal Bug Test"
echo "=========================================="
echo

echo "🖥️  x86_64:"
javac --add-modules jdk.incubator.vector Reproducer.java 2>/dev/null
java --add-modules jdk.incubator.vector Reproducer
echo

echo "🖥️  s390x:"
docker run --platform linux/s390x -v $(pwd):/workspace -w /workspace s390x-java21 bash -c "
    cd /workspace && 
    javac --add-modules jdk.incubator.vector Reproducer.java 2>/dev/null &&
    java --add-modules jdk.incubator.vector Reproducer
"
echo

echo "=========================================="
echo "BUG: x86_64=[6,8,10,12] lane0=6, s390x=[8,6,12,10] lane0=8"
echo "=========================================="
