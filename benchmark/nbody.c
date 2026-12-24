#include "nbody.h"

static inline Body *body_at(Body *bodies, int i) {
    return &bodies[i];
}

int main(int argc, char **argv) {
    return run_nbody(argc, argv);
}
