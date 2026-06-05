let
  hexDigits = ["0" "1" "2" "3" "4" "5" "6" "7" "8" "9" "a" "b" "c" "d" "e" "f"];
  toHexChar = n: builtins.elemAt hexDigits n;
  toHex = n: "${toHexChar (n / 16)}${toHexChar (n - (n / 16 * 16))}";
  toChar = n: builtins.fromJSON "\"\\u00${toHex n}\"";

  asciiList =
    builtins.genList (i: {
      name = toString i;
      value =
        if i == 0
        then "x00"
        else toChar i;
    })
    256;
in
  builtins.listToAttrs asciiList
