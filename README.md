# OpenJDK s390x Vector Lane Reversal Bug

## Bug Description

Vector operations on s390x architecture in OpenJDK Java 21 exhibit lane swapping behavior when using `LongVector.fromArray` + `reinterpretAsInts`. This causes incorrect results in vector arithmetic and lane access operations.

## Minimal Reproduction

**File**: `Reproducer.java` (3 lines of Java code)

```java
import jdk.incubator.vector.*;

public class Reproducer {
    public static void main(String[] args) {
        LongVector v1 = LongVector.fromArray(LongVector.SPECIES_128, new long[]{(2L << 32) | 1L, (4L << 32) | 3L}, 0);
        LongVector v2 = LongVector.fromArray(LongVector.SPECIES_128, new long[]{(6L << 32) | 5L, (8L << 32) | 7L}, 0);
        IntVector result = v2.reinterpretAsInts().add(v1.reinterpretAsInts());
        System.out.println(result + " lane0=" + result.lane(0));
    }
}
```

## Expected vs Actual Results

| Architecture | Result | Lane 0 |
|-------------|--------|--------|
| **x86_64** | `[6, 8, 10, 12]` | `6` ✅ |
| **s390x** | `[8, 6, 12, 10]` | `8` ❌ |

**Bug**: Lanes are swapped in pairs (0↔1, 2↔3)

## How to Reproduce

### Prerequisites
- Docker with multi-arch support
- QEMU emulation (if running on x86_64)

### Steps

1. **Build s390x test environment**:
   ```bash
   docker build -f Dockerfile.s390x -t s390x-java21 .
   ```

2. **Run the test**:
   ```bash
   ./compare-results.sh
   ```

### Expected Output
```
🖥️  x86_64:
[6, 8, 10, 12] lane0=6

🖥️  s390x:
[8, 6, 12, 10] lane0=8

BUG: x86_64=[6,8,10,12] lane0=6, s390x=[8,6,12,10] lane0=8
```

## Root Cause

The bug is caused by incorrect lane reversal functions in:
`src/jdk.incubator.vector/unix/native/libsleef/upstream/src/arch/helpers390x_128.h`

**Problematic functions**:
- `vrev21_vd_vd`: swaps lanes 0↔1
- `vrev21_vf_vf`: swaps lanes 0↔1 and 2↔3
- `vreva2_vf_vf`: swaps lane pairs 0,1↔2,3

## Impact

- **WASM SIMD operations** fail on s390x
- **Java Vector API** operations produce incorrect results
- **Vector lane access** returns wrong values
- **Any code using LongVector + reinterpretAsInts** on s390x

## CI/CD

This repository includes a GitHub Actions workflow to automatically reproduce the bug:

- **`.github/workflows/simple.yml`** - Simple workflow that runs `./compare-results.sh`

The CI will:
1. Test on x86_64 (should show correct results)
2. Test on s390x via Docker emulation (should show bug)

## Files

- `Reproducer.java` - Minimal reproduction (3 lines)
- `compare-results.sh` - Test runner script
- `Dockerfile.s390x` - s390x test environment
- `.github/workflows/simple.yml` - CI/CD workflow
- `README.md` - This file
