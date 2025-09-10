import jdk.incubator.vector.*;

public class Reproducer {
    public static void main(String[] args) {
        // Minimal reproduction of s390x lane reversal bug
        // Just 3 lines of code that show the issue
        
        LongVector v1 = LongVector.fromArray(LongVector.SPECIES_128, new long[]{(2L << 32) | 1L, (4L << 32) | 3L}, 0);
        LongVector v2 = LongVector.fromArray(LongVector.SPECIES_128, new long[]{(6L << 32) | 5L, (8L << 32) | 7L}, 0);
        IntVector result = v2.reinterpretAsInts().add(v1.reinterpretAsInts());
        
        System.out.println(result + " lane0=" + result.lane(0));
    }
}
