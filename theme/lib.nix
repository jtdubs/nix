let
  palette = builtins.fromJSON (builtins.readFile ./palette.json);
  keys = builtins.attrNames palette;
  from = map (k: "\${palette.${k}}") keys;
  to = map (k: palette.${k}) keys;
in
{
  inherit palette;

  # Substitute ${palette.<name>} placeholders in a string
  renderString = str: builtins.replaceStrings from to str;

  # Read a config file and substitute ${palette.<name>} placeholders
  render = path: builtins.replaceStrings from to (builtins.readFile path);
}
