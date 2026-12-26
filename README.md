# NixOS configuration

## Architecture

Each host combines local policy under `hosts/HOSTNAME/` with reusable implementations under `modules/`. The overview below shows how those pieces are composed and where user configuration crosses the NixOS/Home Manager boundary.

```text
                              flake.nix
   external inputs + shared wiring + nixosSystem / lib/make-vm.nix
                                  |
                                  v
                     nixosConfigurations.HOST
                                  |
       +--------------------------+---------------------------+
       |                                                      |
       v                                                      v
+-------------------------+                        +-------------------------+
| Host-local policy       |                        | Reusable implementation |
| hosts/HOST/             |                        | modules/                |
|                         |      my.* options      |                         |
| nixos/                  |----------------------->| nixos/                  |
| system + machine policy |                        | os/ infra/ services/    |
|                         |                        |                         |
| users/USER/home/        |------ my.home.* ------>| home/                   |
| per-user policy         |                        | apps/ dev/ infra/       |
+------------+------------+                        +------------+------------+
             |                                                  |
             | imports and registers users                      |
             v                                                  |
  hosts/HOST/users/USER/default.nix                             |
  NixOS account + Home Manager registration                     |
             |                                                  |
             +--------------------------+-----------------------+
                                        v
                       NixOS system + per-user environments
```

The arrows show composition and configuration, not runtime calls. Host-local files choose what a machine or user needs and set options; shared modules define those options and implement the selected behavior. `flake.nix` supplies both sides to each host evaluation.

### `my.*` namespaces

| Namespace | Module system | Purpose |
|---|---|---|
| `my.os` | NixOS | OS policy and capabilities |
| `my.infra` | NixOS | Storage, secrets, and system infrastructure |
| `my.services` | NixOS | System services |
| `my.users` | NixOS, host-local | User accounts and their Home Manager integration |
| `my.home` | Home Manager | Per-user applications and development environments |

`my.home` has three subdivisions:

- `my.home.apps`: applications and desktop tools.
- `my.home.dev`: development environments, currently `python` and `r`.
- `my.home.infra`: user-level infrastructure:
  - `my.home.infra.sops`: SOPS configuration.
  - `my.home.infra.persistence`: optional persistence contributions. Host-local configuration selects the path and translates these contributions to the selected persistence backend.

### `hosts/`

Host-specific policy, with system configuration under `nixos/` and unified user configuration under `users/`. `flake.nix` selects `hosts/HOSTNAME/nixos/` as the system entry point.

### `hosts/*/nixos/`

Host identity, hardware, storage, networking, and enabled features. The NixOS entry point imports host-local users from `../users/`.

### `hosts/*/users/`

One directory per user. `USER/default.nix` defines the NixOS account and registers `USER/home/` with Home Manager. Every declared user uses Home Manager, controlled by the same `my.users.USER.enable` option as the account.

### `modules/nixos/`

Reusable NixOS options and mechanisms. The default collection covers OS, shared infrastructure, and services; specialised modules such as `infra/microvm/storage.nix` are selected explicitly in `flake.nix`.

### `modules/home/`

Reusable Home Manager application and development modules. Hosts enable only what they need.

### External modules

External NixOS modules are selected directly in each host's module list in `flake.nix`. Shared Home Manager wiring is defined once there and reused by applicable systems.

### `lib/`

Reusable builders. `make-vm.nix` adds MicroVM support without prescribing users, storage, or host policy.
