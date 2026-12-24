// The Computer Language Benchmarks Game, n-body (BSD-3-Clause)
// Copyright © 2004-2008 Brent Fulgham, 2005-2025 Isaac Gouy. All rights reserved.
// See nbody.LICENSE for the full notice and terms.
// Algorithm by Mark C. Lewis, modified by Chad Whipkey
// https://benchmarksgame-team.pages.debian.net/benchmarksgame/program/nbody-javavm-2.html
// Body layout and initial conditions from Christoph Bauer's C implementation
// https://benchmarksgame-team.pages.debian.net/benchmarksgame/program/nbody-gcc-1.html

use std::env;
use std::process;

const PI: f64 = 3.141592653589793;
const SOLAR_MASS: f64 = 4.0 * PI * PI;
const DAYS_PER_YEAR: f64 = 365.24;
const DT: f64 = 0.01;

#[derive(Default)]
struct Body {
    x: f64,
    y: f64,
    z: f64,
    vx: f64,
    vy: f64,
    vz: f64,
    mass: f64,
}

// Set the Sun's velocity to cancel the planets' momentum. The Sun starts
// at rest at index zero, so it contributes nothing to the initial sum.
fn offset_momentum(bodies: &mut [Body; 5]) {
    let (mut px, mut py, mut pz) = (0.0, 0.0, 0.0);
    for b in bodies.iter() {
        px += b.vx * b.mass;
        py += b.vy * b.mass;
        pz += b.vz * b.mass;
    }
    bodies[0].vx = -px / SOLAR_MASS;
    bodies[0].vy = -py / SOLAR_MASS;
    bodies[0].vz = -pz / SOLAR_MASS;
}

// Update both velocities once per pair. Move the bodies only after all pairs
// have used the positions from the start of the step.
fn advance(bodies: &mut [Body; 5]) {
    for i in 0..bodies.len() {
        let (first, rest) = bodies.split_at_mut(i + 1);
        let a = &mut first[i];
        for b in rest {
            let dx = a.x - b.x;
            let dy = a.y - b.y;
            let dz = a.z - b.z;
            let d2 = dx * dx + dy * dy + dz * dz;
            let mag = DT / (d2 * d2.sqrt());

            a.vx -= dx * b.mass * mag;
            a.vy -= dy * b.mass * mag;
            a.vz -= dz * b.mass * mag;
            b.vx += dx * a.mass * mag;
            b.vy += dy * a.mass * mag;
            b.vz += dz * a.mass * mag;
        }
    }

    for b in bodies {
        b.x += DT * b.vx;
        b.y += DT * b.vy;
        b.z += DT * b.vz;
    }
}

fn energy(bodies: &[Body; 5]) -> f64 {
    let mut total = 0.0;
    for (i, a) in bodies.iter().enumerate() {
        let v2 = a.vx * a.vx + a.vy * a.vy + a.vz * a.vz;
        total += 0.5 * a.mass * v2;
        for b in &bodies[i + 1..] {
            let dx = a.x - b.x;
            let dy = a.y - b.y;
            let dz = a.z - b.z;
            let distance = (dx * dx + dy * dy + dz * dz).sqrt();
            total -= a.mass * b.mass / distance;
        }
    }
    total
}

fn main() {
    let mut args = env::args().skip(1);
    let steps = args.next().and_then(|s| s.parse::<i32>().ok());
    let Some(steps) = steps.filter(|&n| n >= 0 && args.next().is_none()) else {
        eprintln!("Usage: nbody-rs <nonnegative iteration count>");
        process::exit(1);
    };

    let mut bodies = [
        Body {
            mass: SOLAR_MASS,
            ..Body::default()
        },
        // Jupiter
        Body {
            x: 4.84143144246472090,
            y: -1.16032004402742839,
            z: -0.103622044471123109,
            vx: 0.00166007664274403694 * DAYS_PER_YEAR,
            vy: 0.00769901118419740425 * DAYS_PER_YEAR,
            vz: -0.0000690460016972063023 * DAYS_PER_YEAR,
            mass: 0.000954791938424326609 * SOLAR_MASS,
        },
        // Saturn
        Body {
            x: 8.34336671824457987,
            y: 4.12479856412430479,
            z: -0.403523417114321381,
            vx: -0.00276742510726862411 * DAYS_PER_YEAR,
            vy: 0.00499852801234917238 * DAYS_PER_YEAR,
            vz: 0.0000230417297573763929 * DAYS_PER_YEAR,
            mass: 0.000285885980666130812 * SOLAR_MASS,
        },
        // Uranus
        Body {
            x: 12.8943695621391310,
            y: -15.1111514016986312,
            z: -0.223307578892655734,
            vx: 0.00296460137564761618 * DAYS_PER_YEAR,
            vy: 0.00237847173959480950 * DAYS_PER_YEAR,
            vz: -0.0000296589568540237556 * DAYS_PER_YEAR,
            mass: 0.0000436624404335156298 * SOLAR_MASS,
        },
        // Neptune
        Body {
            x: 15.3796971148509165,
            y: -25.9193146099879641,
            z: 0.179258772950371181,
            vx: 0.00268067772490389322 * DAYS_PER_YEAR,
            vy: 0.00162824170038242295 * DAYS_PER_YEAR,
            vz: -0.0000951592254519715870 * DAYS_PER_YEAR,
            mass: 0.0000515138902046611451 * SOLAR_MASS,
        },
    ];

    offset_momentum(&mut bodies);
    println!("{:.9}", energy(&bodies));
    for _ in 0..steps {
        advance(&mut bodies);
    }
    println!("{:.9}", energy(&bodies));
}
