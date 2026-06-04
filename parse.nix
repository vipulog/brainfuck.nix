{
  program,
  inputs ? [],
}: let
  ascii = import ./ascii.nix;
  jumps = import ./jumptable.nix program;

  state = {
    tape = [0];
    dp = 0;
    ip = 0;
    inherit inputs;
    output = "";
  };

  wrap = x:
    if x < 0
    then 255
    else if x > 255
    then 0
    else x;

  processCmd = cmd: state: let
    tapeLength = builtins.length state.tape;
    currentVal = builtins.elemAt state.tape state.dp;

    updateTape = value:
      builtins.genList (
        i:
          if i == state.dp
          then value
          else builtins.elemAt state.tape i
      )
      tapeLength;

    growTape =
      builtins.genList (
        i:
          if i == tapeLength
          then 0
          else builtins.elemAt state.tape i
      )
      (tapeLength + 1);

    onIncrementCmd = let
      updates.tape = updateTape (wrap (currentVal + 1));
    in
      state // updates;

    onDecrementCmd = let
      updates.tape = updateTape (wrap (currentVal - 1));
    in
      state // updates;

    onMoveLeftCmd = let
      newDp = state.dp - 1;

      updates.dp =
        if newDp >= 0
        then newDp
        else state.dp;
    in
      state // updates;

    onMoveRightCmd = let
      newDp = state.dp + 1;

      updates = {
        dp = newDp;
        tape =
          if newDp >= tapeLength
          then growTape
          else state.tape;
      };
    in
      state // updates;

    onOutputCmd = let
      updates.output =
        state.output
        + (builtins.elemAt ascii currentVal);
    in
      state // updates;

    onJumpFwdCmd = let
      updates.ip =
        if currentVal == 0
        then jumps.${toString state.ip}
        else state.ip;
    in
      state // updates;

    onJumpBckCmd = let
      updates.ip =
        if currentVal != 0
        then jumps.${toString state.ip}
        else state.ip;
    in
      state // updates;

    onInputCmd = builtins.throw "symbol ',' not implemented";
  in
    if cmd == "+"
    then onIncrementCmd
    else if cmd == "-"
    then onDecrementCmd
    else if cmd == "<"
    then onMoveLeftCmd
    else if cmd == ">"
    then onMoveRightCmd
    else if cmd == "."
    then onOutputCmd
    else if cmd == "["
    then onJumpFwdCmd
    else if cmd == "]"
    then onJumpBckCmd
    else if cmd == ","
    then onInputCmd
    else
      builtins.throw ''
        invalid symbol ${cmd} at position ${toString state.ip}
      '';

  walk = state:
    if state.ip >= builtins.stringLength program
    then state
    else let
      cmd = builtins.substring state.ip 1 program;
      newState = processCmd cmd state;

      nextState =
        if newState.ip == state.ip
        then newState // {ip = state.ip + 1;}
        else newState;
    in
      walk nextState;
in
  (walk state).output
