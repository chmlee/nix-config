# NixOS configuration

## Architecture

Each host combines local policy under `hosts/HOSTNAME/nixos/` and Home Manager policy under `hosts/HOSTNAME/users/USER/home/` with shared module collections.

```mermaid
flowchart LR
    subgraph HOST["hosts/HOSTNAME/"]
        direction TB
        HN["nixos/"]
        UH["users/USER/home/"]
    end

    subgraph MODULES["Module collections"]
        direction TB

        subgraph NIXOS["modules/nixos/"]
            direction TB
            NO["os/"]
            NI["infra/"]
            NS["services/"]
        end

        subgraph HOME["modules/home/"]
            direction TB
            HA["apps/"]
            HD["dev/"]
            HI["infra/"]
        end
    end

    HN --> NIXOS
    UH --> HOME
```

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
