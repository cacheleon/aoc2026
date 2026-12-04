let fits s p =
  let n = String.length s in
  let seen = Bytes.make p '?' in
  let rec go i =
    i >= n ||
    (let c = s.[i] in
     let r = i mod p in
     if c = '?' then go (i + 1)
     else if Bytes.get seen r = '?' then (Bytes.set seen r c; go (i + 1))
     else Bytes.get seen r = c && go (i + 1))
  in
  go 0

let cost s =
  let rec find p = if fits s p then p else find (p + 1) in
  find 1

let () =
  let lines = 
    In_channel.input_lines stdin
    |> List.filter (fun s -> s <> "")
  in
  let total =
    lines
    |> List.map cost
    |> List.fold_left ( + ) 0
  in
  Printf.printf "%d\n" total

