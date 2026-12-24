#include "nbody.h"

static inline Body *body_at(Body *bodies, int i) {
    if (!bodies || i < 0 || i >= body_count) {
        fprintf(stderr, "Body index out of bounds: %d (length: %d)\n", i, body_count);
        exit(1);
    }
    return &bodies[i];
}

int main(int argc, char **argv) {
    return run_nbody(argc, argv);
}
