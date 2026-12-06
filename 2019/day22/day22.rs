// Copyright 2026 Trevor Stone
//
// Use of this source code is governed by an MIT-style
// license that can be found in the LICENSE file or at
// https://opensource.org/licenses/MIT.

//! # Advent of Code 2019 day 22
//! Read the puzzle at <https://adventofcode.com/2019/day/22>

mod runner;

use Action::*;
use runner::Day;
use std::process::ExitCode;

pub struct Day22 {}

impl Day for Day22 {
  fn part1(lines: &[&str]) -> String {
    let instructions: Vec<_> = lines.into_iter().map(|line| parse_line(line)).collect();
    // let deck_size = if lines.len() < 20 { 10 } else { 10007 };
    let deck_size = if lines.len() < 20 { 13 } else { 10007 };
    let mut deck: Vec<usize> = (0..deck_size).collect();
    instructions.iter().for_each(|a| a.apply(&mut deck));
    for i in 0..deck_size {
      let came_from = instructions
        .iter()
        .rev()
        .fold(i as i128, |x, a| a.reverse_position_shift_factor(x as i128, deck_size as i128, 1));
      if came_from != deck[i] as i128 {
        eprintln!("position {i} has {} which came from {came_from}", deck[i]);
      }
    }
    if deck_size <= 2019 {
      deck.iter().map(|c| c.to_string()).collect::<Vec<_>>().join(" ")
    } else {
      deck.iter().enumerate().find(|(_, c)| **c == 2019).map(|(i, _)| i).unwrap().to_string()
    }
  }

  fn part2(lines: &[&str]) -> String {
    let instructions: Vec<_> = lines.into_iter().map(|line| parse_line(line)).collect();
    // let (deck_size, index) = if lines.len() < 20 { (10, 9) } else { (119315717514047, 2020) };
    let (deck_size, index) = if lines.len() < 20 { (13, 3) } else { (119315717514047i128, 2020) };
    {
      let mut s = index.to_string();
      for a in instructions.iter().rev() {
        s = a.around(deck_size as usize, &s);
      }
      eprintln!("full expansion:\n{s}");
    }
    // let iterations = 101741582076661;
    let iterations = 3;
    // TODO print some iterations to see if this is right
    let came_from = instructions[0].distribute(index, deck_size, iterations, 1, &instructions[1..]);
    // let came_from = instructions.iter().rev().fold(index, |x, a| {
    //   a.reverse_position_shift_factor(x as i128, deck_size as i128, iterations)
    // });
    if deck_size < 100 && iterations < 1000 {
      let mut deck: Vec<_> = (0..deck_size as usize).collect();
      eprintln!("0: {}", deck.iter().map(|c| c.to_string()).collect::<Vec<_>>().join(" "));
      for i in 1..=iterations {
        instructions.iter().for_each(|a| a.apply(&mut deck));
        eprintln!("{i}: {}", deck.iter().map(|c| c.to_string()).collect::<Vec<_>>().join(" "));
      }
      if deck[index as usize] != came_from as usize {
        eprintln!("deck[{index}] is {}, not {came_from}", deck[index as usize]);
      }
    }
    came_from.to_string()
  }

  // fn part2(lines: &[&str]) -> String {
  //   let instructions: Vec<_> = lines.into_iter().map(|line| parse_line(line)).collect();
  //   // let (deck_size, index) = if lines.len() < 20 { (10, 9) } else { (119315717514047, 2020) };
  //   let (deck_size, index) = if lines.len() < 20 { (13, 3) } else { (119315717514047, 2020) };
  //   // let iterations = 101741582076661usize;
  //   // let iterations = 25;
  //   let iterations = 20;
  //   if deck_size < 3000 && iterations < 100 {
  //     let mut deck: Vec<usize> = (0..deck_size).collect();
  //     for i in 1..=iterations {
  //       instructions.iter().for_each(|a| a.apply(&mut deck));
  //       eprintln!(
  //         "{i} shuffles: {}",
  //         deck.iter().map(|c| format!("{c:x}")).collect::<Vec<_>>().join("")
  //       );
  //     }
  //   }
  //   let mut came_from = index;
  //   let mut cycle_size = 0;
  //   loop {
  //     cycle_size += 1;
  //     came_from =
  //       instructions.iter().rev().fold(came_from, |i, a| a.reverse_position_shift(i, deck_size));
  //     if came_from == index {
  //       break;
  //     }
  //     if cycle_size == iterations {
  //       return came_from.to_string();
  //     }
  //     if cycle_size % 100_000 == 0 {
  //       eprintln!("iteration {cycle_size} came from {came_from}");
  //     }
  //   }
  //   eprintln!("{index} cycles after {cycle_size} shuffles");
  //   for _ in 0..(iterations % cycle_size) {
  //     came_from =
  //       instructions.iter().rev().fold(came_from, |i, a| a.reverse_position_shift(i, deck_size));
  //   }
  //   came_from.to_string()
  //   // ((deck_size + cycle - index) % deck_size).to_string()
  //   // let cycle = (deck_size + index - came_from) % deck_size;
  //   // let big_cycle = big_multiply_mod(cycle, iterations, deck_size);
  //   // ((deck_size + index - big_cycle) % deck_size).to_string()
  // }

  // fn part2(lines: &[&str]) -> String {
  //   // for x in [7, 33, 42] {
  //   //   for y in [3, 5, 10] {
  //   //     eprintln!("{x} * {y} % 100 = {}", x * y % 100);
  //   //     eprintln!("big {x} * {y} % 100 = {}", big_multiply_mod(x, y, 100));
  //   //   }
  //   // }
  //   let instructions = lines.into_iter().map(|line| parse_line(line));
  //   let (deck_size, index) = if lines.len() < 20 { (10, 9) } else { (119315717514047, 2020) };
  //   // let iterations = 101741582076661;
  //   let iterations = 1;
  //   let after_one = instructions.fold(0, |i, a| a.position_shift(i, deck_size));
  //   let cycle = (deck_size + after_one - index) % deck_size; //(deck_size + after_one - index) % deck_size;
  //   // ((index + big_multiply_mod(cycle, iterations, deck_size)) % deck_size).to_string()
  //   let big_cycle = big_multiply_mod(cycle, iterations, deck_size);
  //   let answer = dbg!(dbg!(deck_size) + dbg!(index) - dbg!(big_cycle));
  //   (answer % deck_size).to_string()
  //   // if cycle == 0 {
  //   //   return index.to_string();
  //   // }
  //   // let mut steps = iterations;
  //   // let mut cur = index;
  //   // let chunk_size = usize::MAX / 2 / cycle;
  //   // let cycle_steps = deck_size / cycle;
  //   // eprintln!(
  //   //   "one {after_one} cycle {cycle} div {cycle_steps} d-c {} chunk {chunk_size}",
  //   //   deck_size - cycle,
  //   // );
  //   // while steps > chunk_size {
  //   //   cur = (cur + cycle * chunk_size) % deck_size;
  //   //   steps -= chunk_size;
  //   // }
  //   // // TODO 113719991484571 too high
  //   // // TODO 2873176549777
  //   // // TODO 45458769068398 too low
  //   // cur = (cur + cycle * steps) % deck_size;
  //   // cur.to_string()
  //   // // while steps > cycle_steps {
  //   // //   cur = (cur + cycle_steps * cycle) % deck_size;
  //   // //   steps -= cycle_steps;
  //   // // }
  //   // // ((steps * cycle) % deck_size).to_string()
  //   // // ((index + cycle * iterations) % deck_size).to_string()
  // }

  fn day_name() -> &'static str { "Day22" }
}

fn big_multiply_mod(a: usize, b: usize, m: usize) -> usize {
  if a == 0 || b == 0 {
    return 0;
  }
  let chunk = usize::MAX / 2 / a;
  let mut answer = 0;
  for _ in (chunk..=a).step_by(chunk) {
    answer = (answer + b * chunk) % m;
  }
  answer = (b * (a % chunk)) % m;
  // a * b % m may overflow if a * b > usize::MAX, so do long multiplication and add modulo m
  // let mut answer: usize = 0;
  // for i in 0..usize::BITS {
  //   let x = a & (1 << i);
  //   for j in 0..usize::BITS {
  //     let y = b & (1 << j);
  //     eprintln!("i {i} j {j} x {x} y {y}");
  //     answer = (answer + x * y) % m;
  //   }
  // }
  answer
}

fn parse_line(line: &str) -> Action {
  let (prestack, preinc, precut) = ("deal into new stack", "deal with increment ", "cut ");
  if line == prestack {
    DealStack
  } else if line.starts_with(preinc) {
    DealIncrement(line[preinc.len()..].parse().unwrap())
  } else if line.starts_with(precut) {
    Cut(line[precut.len()..].parse().unwrap())
  } else {
    panic!("Unknown instruction {line}")
  }
}

#[derive(Clone, Copy, Debug, Eq, Hash, PartialEq)]
enum Action {
  DealStack,
  DealIncrement(usize),
  Cut(isize),
}

impl Action {
  fn apply(self, input: &mut Vec<usize>) {
    match self {
      DealStack => input.reverse(),
      DealIncrement(x) => {
        let mut temp = vec![0; input.len()]; // TODO can it be done in place?
        for i in 0..input.len() {
          temp[i * x % input.len()] = input[i];
        }
        for i in 0..input.len() {
          input[i] = temp[i];
        }
      }
      Cut(x) if x < 0 => input.rotate_right(x.abs() as usize),
      Cut(x) => input.rotate_left(x as usize),
    }
  }

  // fn position_shift(self, original: usize, size: usize) -> usize {
  //   (match self {
  //     DealStack => size - original - 1,
  //     DealIncrement(x) => original * x,
  //     Cut(x) if x < 0 => original + x.abs() as usize,
  //     Cut(x) => size - x as usize + original,
  //   }) % size
  // }

  fn reverse_position_shift(self, end: usize, size: usize) -> usize {
    (match self {
      DealStack => size - end - 1,
      DealIncrement(i) =>
        if end == 0 {
          0
        } else {
          let (d, x, _y) = euclid_gcd(i, size);
          // eprintln!("gcd({i}, {size}) = ({d}, {x}, {y}) * {end}");
          assert_eq!(1, d);
          // x.rem_euclid(size as isize) as usize * end
          // big_multiply_mod(x.rem_euclid(size as isize) as usize, end, size)
          ((x.rem_euclid(size as isize) as u128 * end as u128) % size as u128) as usize
        },
      Cut(x) if x < 0 => size - x.abs() as usize + end,
      Cut(x) => end + x as usize,
    }) % size
  }

  fn reverse_position_shift_factor(self, end: i128, size: i128, factor: i128) -> i128 {
    (match self {
      // DealStack => factor * (size - end - 1),
      DealStack => (size - end - 1) * (factor % 2),
      DealIncrement(i) =>
        if end == 0 {
          0
        } else {
          let (d, x, y) = euclid_gcd_i128(i as i128, size);
          // eprintln!("gcd({i}, {size}) = ({d}, {x}, {y}) * {end}");
          assert_eq!(1, d, "gcd({i}, {size}) = {d} != 1; x={x}, y={y}");
          // x.rem_euclid(size as isize) as i128 * end
          // big_multiply_mod(x.rem_euclid(size as isize) as i128, end, size)
          // ((x.rem_euclid(size) * end) % size) as i128
          // (x * end)
          powermod(x, factor, size) * end
        },
      // Cut(x) if x < 0 => factor * (size - x.abs() as i128 + end),
      // Cut(x) => factor * (end + x as i128),
      // TODO I think this is end + factor * x, don't need special abs case
      Cut(x) if x < 0 => end - factor * (x.abs() as i128),
      Cut(x) => end + factor * (x as i128),
    })
    .rem_euclid(size)
  }

  fn distribute(self, end: i128, size: i128, factor: i128, accum: i128, rest: &[Action]) -> i128 {
    if rest.is_empty() {
      end
    } else {
      match self {
        DealStack => {
          let (d, x, _y) = euclid_gcd_i128((accum - 1), size);
          (accum * (powermod(accum, factor, size) - 1) * x).rem_euclid(size) * (size - 1)
            - rest[0].distribute(end, size, factor, accum, &rest[1..])
        }
        DealIncrement(i) => {
          let (d, x, _y) = euclid_gcd_i128(i as i128, size);
          assert_eq!(1, d);
          let acc = (accum * powermod(x, factor, size)).rem_euclid(size);
          rest[0].distribute(end, size, factor, acc, &rest[1..])
        }
        Cut(i) => {
          let (d, x, _y) = euclid_gcd_i128((accum - 1), size);
          (accum * (powermod(accum, factor, size) - 1) * x).rem_euclid(size) * i as i128
            + rest[0].distribute(end, size, factor, accum, &rest[1..])
        }
      }
      .rem_euclid(size)
    }
  }

  fn around(self, size: usize, inner: &str) -> String {
    match self {
      DealStack => format!("({} - {inner})", size - 1),
      DealIncrement(i) => {
        let (_d, x, _y) = euclid_gcd(i as usize, size);
        format!("({} * {inner})", x.rem_euclid(size as isize))
      }
      Cut(i) => format!("({i} + {inner})"),
    }
  }
}

fn powermod(base: i128, exp: i128, m: i128) -> i128 {
  let (mut b, mut e) = (base, exp);
  let mut r = 1;
  b = b % m;
  while e > 0 {
    if e % 2 == 1 {
      r = (r * b) % m;
    }
    b = (b * b) % m;
    e = e >> 1;
  }
  r
}

fn euclid_gcd(a: usize, b: usize) -> (usize, isize, isize) {
  if b == 0 {
    return (a, 1, 0);
  }
  let (d, x1, y1) = euclid_gcd(b, a % b);
  (d, y1, x1 - y1 * (a / b) as isize)
}

fn euclid_gcd_i128(a: i128, b: i128) -> (i128, i128, i128) {
  if b == 0 {
    return (a, 1, 0);
  }
  let (d, x1, y1) = euclid_gcd_i128(b, a % b);
  (d, y1, x1 - y1 * (a / b) as i128)
}

pub fn main() -> ExitCode { runner::run_day::<Day22>() }
