// The Computer Language Benchmarks Game, n-body (BSD-3-Clause)
// Copyright © 2004-2008 Brent Fulgham, 2005-2025 Isaac Gouy. All rights reserved.
// See nbody.LICENSE for the full notice and terms.
// Algorithm by Mark C. Lewis, modified by Chad Whipkey
// https://benchmarksgame-team.pages.debian.net/benchmarksgame/program/nbody-javavm-2.html
// Body layout and initial conditions from Christoph Bauer's C implementation
// https://benchmarksgame-team.pages.debian.net/benchmarksgame/program/nbody-gcc-1.html

package main

import (
	"fmt"
	"math"
	"os"
	"strconv"
)

// Throughout the simulation, explicit float64 conversions round products
// before addition or subtraction.

const dt = 0.01

// Variables give each factor float64 precision before the initial products.
var (
	pi          = 3.141592653589793
	solarMass   = 4.0 * pi * pi
	daysPerYear = 365.24
)

type body struct {
	x, y, z    float64
	vx, vy, vz float64
	mass       float64
}

// Set the Sun's velocity to cancel the planets' momentum. The Sun starts
// at rest at index zero, so it contributes nothing to the initial sum.
func offsetMomentum(bodies *[5]body) {
	var px, py, pz float64
	for i := range bodies {
		b := &bodies[i]
		px += float64(b.vx * b.mass)
		py += float64(b.vy * b.mass)
		pz += float64(b.vz * b.mass)
	}
	bodies[0].vx = -px / solarMass
	bodies[0].vy = -py / solarMass
	bodies[0].vz = -pz / solarMass
}

func lengthSquared(x, y, z float64) float64 {
	return float64(x*x) + float64(y*y) + float64(z*z)
}

// Update both velocities once per pair. Move the bodies only after all pairs
// have used the positions from the start of the step.
func advance(bodies *[5]body) {
	for i := range bodies {
		a := &bodies[i]
		for j := i + 1; j < len(bodies); j++ {
			b := &bodies[j]
			dx := a.x - b.x
			dy := a.y - b.y
			dz := a.z - b.z
			d2 := lengthSquared(dx, dy, dz)
			mag := dt / (d2 * math.Sqrt(d2))

			a.vx -= float64(dx * b.mass * mag)
			a.vy -= float64(dy * b.mass * mag)
			a.vz -= float64(dz * b.mass * mag)
			b.vx += float64(dx * a.mass * mag)
			b.vy += float64(dy * a.mass * mag)
			b.vz += float64(dz * a.mass * mag)
		}
	}

	for i := range bodies {
		b := &bodies[i]
		b.x += float64(dt * b.vx)
		b.y += float64(dt * b.vy)
		b.z += float64(dt * b.vz)
	}
}

func energy(bodies *[5]body) float64 {
	total := 0.0
	for i := range bodies {
		a := &bodies[i]
		total += float64(0.5 * a.mass * lengthSquared(a.vx, a.vy, a.vz))
		for j := i + 1; j < len(bodies); j++ {
			b := &bodies[j]
			dx := a.x - b.x
			dy := a.y - b.y
			dz := a.z - b.z
			distance := math.Sqrt(lengthSquared(dx, dy, dz))
			total -= a.mass * b.mass / distance
		}
	}
	return total
}

func usage() {
	fmt.Fprintln(os.Stderr, "Usage: nbody-go <nonnegative iteration count>")
	os.Exit(1)
}

func main() {
	if len(os.Args) != 2 {
		usage()
	}
	steps, err := strconv.ParseInt(os.Args[1], 10, 32)
	if err != nil || steps < 0 {
		usage()
	}

	bodies := [5]body{
		{mass: solarMass},
		// Jupiter
		{4.84143144246472090, -1.16032004402742839, -0.103622044471123109,
			0.00166007664274403694 * daysPerYear,
			0.00769901118419740425 * daysPerYear,
			-0.0000690460016972063023 * daysPerYear,
			0.000954791938424326609 * solarMass},
		// Saturn
		{8.34336671824457987, 4.12479856412430479, -0.403523417114321381,
			-0.00276742510726862411 * daysPerYear,
			0.00499852801234917238 * daysPerYear,
			0.0000230417297573763929 * daysPerYear,
			0.000285885980666130812 * solarMass},
		// Uranus
		{12.8943695621391310, -15.1111514016986312, -0.223307578892655734,
			0.00296460137564761618 * daysPerYear,
			0.00237847173959480950 * daysPerYear,
			-0.0000296589568540237556 * daysPerYear,
			0.0000436624404335156298 * solarMass},
		// Neptune
		{15.3796971148509165, -25.9193146099879641, 0.179258772950371181,
			0.00268067772490389322 * daysPerYear,
			0.00162824170038242295 * daysPerYear,
			-0.0000951592254519715870 * daysPerYear,
			0.0000515138902046611451 * solarMass},
	}

	offsetMomentum(&bodies)
	fmt.Printf("%.9f\n", energy(&bodies))
	for step := int64(0); step < steps; step++ {
		advance(&bodies)
	}
	fmt.Printf("%.9f\n", energy(&bodies))
}
