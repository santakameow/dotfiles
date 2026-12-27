let
    sakanai = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAdlcjFtISF+IZ8I6+G48VcpsaCbTNpdzX7TfX+MIrPe";

    akane = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKELkR8orrxjoFocwIbLfRDt+3Wh+7dFn8qCOeOgqYcB root@akane";
in
{
    "password.age".publicKeys = [ sakanai akane ];
    "ph-one.age".publicKeys = [ sakanai akane ];
    "ph-two.age".publicKeys = [ sakanai akane ];
    "ph-three.age".publicKeys = [ sakanai akane ];
}
