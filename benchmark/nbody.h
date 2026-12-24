// The Computer Language Benchmarks Game, n-body (BSD-3-Clause)
// Copyright © 2004-2008 Brent Fulgham, 2005-2025 Isaac Gouy. All rights reserved.
// See nbody.LICENSE for the full notice and terms.
// Algorithm by Mark C. Lewis, modified by Chad Whipkey
// https://benchmarksgame-team.pages.debian.net/benchmarksgame/program/nbody-javavm-2.html
// Body layout and initial conditions from Christoph Bauer's C implementation
// https://benchmarksgame-team.pages.debian.net/benchmarksgame/program/nbody-gcc-1.html

#ifndef NBODY_H
#define NBODY_H

#include <errno.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

enum { body_count = 5 };
static const double pi = 3.141592653589793;
static const double solar_mass = 4.0 * pi * pi;
static const double days_per_year = 365.24;
static const double dt = 0.01;

typedef struct {
    double x, y, z;
    double vx, vy, vz;
    double mass;
} Body;

// Each C variant supplies its own indexing operation.
static inline Body *body_at(Body *bodies, int i);

// Set the Sun's velocity to cancel the planets' momentum. The Sun starts
// at rest at index zero, so it contributes nothing to the initial sum.
static void offset_momentum(Body *bodies) {
    double px = 0.0, py = 0.0, pz = 0.0;
    for (int i = 0; i < body_count; ++i) {
        const Body *b = body_at(bodies, i);
        px += b->vx * b->mass;
        py += b->vy * b->mass;
        pz += b->vz * b->mass;
    }
    Body *sun = body_at(bodies, 0);
    sun->vx = -px / solar_mass;
    sun->vy = -py / solar_mass;
    sun->vz = -pz / solar_mass;
}

// Update both velocities once per pair. Move the bodies only after all pairs
// have used the positions from the start of the step.
static void advance(Body *bodies) {
    for (int i = 0; i < body_count; ++i) {
        Body *a = body_at(bodies, i);
        for (int j = i + 1; j < body_count; ++j) {
            Body *b = body_at(bodies, j);
            double dx = a->x - b->x;
            double dy = a->y - b->y;
            double dz = a->z - b->z;
            double d2 = dx * dx + dy * dy + dz * dz;
            double mag = dt / (d2 * sqrt(d2));

            a->vx -= dx * b->mass * mag;
            a->vy -= dy * b->mass * mag;
            a->vz -= dz * b->mass * mag;
            b->vx += dx * a->mass * mag;
            b->vy += dy * a->mass * mag;
            b->vz += dz * a->mass * mag;
        }
    }

    for (int i = 0; i < body_count; ++i) {
        Body *b = body_at(bodies, i);
        b->x += dt * b->vx;
        b->y += dt * b->vy;
        b->z += dt * b->vz;
    }
}

static double energy(Body *bodies) {
    double total = 0.0;
    for (int i = 0; i < body_count; ++i) {
        const Body *a = body_at(bodies, i);
        double v2 = a->vx * a->vx + a->vy * a->vy + a->vz * a->vz;
        total += 0.5 * a->mass * v2;
        for (int j = i + 1; j < body_count; ++j) {
            const Body *b = body_at(bodies, j);
            double dx = a->x - b->x;
            double dy = a->y - b->y;
            double dz = a->z - b->z;
            double distance = sqrt(dx * dx + dy * dy + dz * dz);
            total -= a->mass * b->mass / distance;
        }
    }
    return total;
}

static int run_nbody(int argc, char **argv) {
    char *end;
    errno = 0;
    long steps = argc == 2 ? strtol(argv[1], &end, 10) : -1;
    if (steps < 0 || steps > INT32_MAX || errno || end == argv[1] || *end) {
        fprintf(stderr, "Usage: %s <nonnegative iteration count>\n", argv[0]);
        return 1;
    }

    Body bodies[body_count] = {
        {.mass = solar_mass}, // Sun
        // Jupiter
        {4.84143144246472090, -1.16032004402742839, -0.103622044471123109,
         0.00166007664274403694 * days_per_year,
         0.00769901118419740425 * days_per_year,
         -0.0000690460016972063023 * days_per_year,
         0.000954791938424326609 * solar_mass},
        // Saturn
        {8.34336671824457987, 4.12479856412430479, -0.403523417114321381,
         -0.00276742510726862411 * days_per_year,
         0.00499852801234917238 * days_per_year,
         0.0000230417297573763929 * days_per_year,
         0.000285885980666130812 * solar_mass},
        // Uranus
        {12.8943695621391310, -15.1111514016986312, -0.223307578892655734,
         0.00296460137564761618 * days_per_year,
         0.00237847173959480950 * days_per_year,
         -0.0000296589568540237556 * days_per_year,
         0.0000436624404335156298 * solar_mass},
        // Neptune
        {15.3796971148509165, -25.9193146099879641, 0.179258772950371181,
         0.00268067772490389322 * days_per_year,
         0.00162824170038242295 * days_per_year,
         -0.0000951592254519715870 * days_per_year,
         0.0000515138902046611451 * solar_mass},
    };

    offset_momentum(bodies);
    printf("%.9f\n", energy(bodies));
    for (long step = 0; step < steps; ++step) {
        advance(bodies);
    }
    printf("%.9f\n", energy(bodies));
    return 0;
}

#endif
