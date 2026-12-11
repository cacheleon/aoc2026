use std::env;
use std::fs;

enum Op {
    Add(i64),
    Sub(i64),
}

enum Cond {
    Always,
    Gt(i64),
    Lt(i64),
}

fn parse(line: &str) -> (Op, Cond) {
    let (instr, cond) = match line.split_once(" if ") {
        Some((i, c)) => (i, Some(c)),
        None => (line, None),
    };

    let rhs = instr.trim_start_matches("acc = ");
    let op = match rhs.strip_prefix("acc + ") {
        Some(x) => Op::Add(x.parse().unwrap()),
        None => Op::Sub(rhs.trim_end_matches(" - acc").parse().unwrap()),
    };

    let cond = match cond {
        None => Cond::Always,
        Some(c) => {
            if let Some(y) = c.strip_prefix("acc < ") {
                Cond::Lt(y.parse().unwrap())
            } else {
                Cond::Gt(c.trim_start_matches("acc > ").parse().unwrap())
            }
        }
    };

    (op, cond)
}

fn run(prog: &[(Op, Cond)], mut acc: i64) -> i64 {
    for (op, cond) in prog {
        let go = match cond {
            Cond::Always => true,
            Cond::Lt(y) => acc < *y,
            Cond::Gt(y) => acc > *y,
        };

        if go {
            acc = match op {
                Op::Add(x) => acc + x,
                Op::Sub(x) => x - acc,
            };
        }
    }
    acc
}

fn main() {
    let path = env::args().nth(1).unwrap_or("input.txt".to_string());
    let text = fs::read_to_string(path).unwrap();
    let prog: Vec<(Op, Cond)> = text
        .lines()
        .filter(|l| !l.trim().is_empty())
        .map(|l| parse(l.trim()))
        .collect();
    println!("{}", run(&prog, 2026));
}
