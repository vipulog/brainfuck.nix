program: let
  state = {
    pos = 0;
    stack = [];
    jumps = {};
  };

  len = builtins.stringLength program;

  processChar = char: state: let
    onOpenChar = let
      updates.stack = [state.pos] ++ state.stack;
    in
      state // updates;

    onCloseChar =
      if state.stack == []
      then
        builtins.throw ''
          unmatched ] at position ${toString state.pos}
        ''
      else let
        openPos = builtins.head state.stack;
        remaining = builtins.tail state.stack;

        updates = {
          stack = remaining;

          jumps =
            state.jumps
            // {
              "${toString openPos}" = state.pos;
              "${toString state.pos}" = openPos;
            };
        };
      in
        state // updates;
  in
    if char == "["
    then onOpenChar
    else if char == "]"
    then onCloseChar
    else state;

  walk = state:
    if state.pos >= len
    then
      if state.stack != []
      then
        builtins.throw ''
          unmatched [ at position ${toString (builtins.head state.stack)}
        ''
      else state
    else let
      char = builtins.substring state.pos 1 program;
      newState = processChar char state;
    in
      walk (newState // {pos = state.pos + 1;});
in
  (walk state).jumps
