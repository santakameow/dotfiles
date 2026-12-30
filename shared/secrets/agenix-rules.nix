let
    sakanai = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAdlcjFtISF+IZ8I6+G48VcpsaCbTNpdzX7TfX+MIrPe";

    users = [sakanai];

    akane = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKELkR8orrxjoFocwIbLfRDt+3Wh+7dFn8qCOeOgqYcB root@akane";
    pillow = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGxNcHIUemnYPofKW6y1Ec4NbZXSQPkZD6lYVnjzbiwa root@nixos";
    freya = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICeNNqEeDOobHzahYP64AGf6+QtV7W4ZibSOTpfcp6jZ root@nixos";

    systems = [akane pillow freya];
in
{
    "ph-one.age".publicKeys = users ++ systems;
    "ph-two.age".publicKeys = users ++ systems;
    "ph-three.age".publicKeys = users ++ systems;
}
