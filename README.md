# NixOS configuration

## Architecture

`flake.nix` is the composition root: each system receives one host entry point plus either the default shared NixOS module collection or selected local and external modules. Solid arrows show build or module composition; the dashed arrow shows Home Manager's shared-module injection.

```mermaid
flowchart TD
    subgraph NIXOS["NixOS"]
        direction LR
        OS["my.os"]
        INFRA["my.infra"]
        SERVICES["my.services"]
    end

    subgraph HOME["Home Manager"]
        direction LR
        APPS["my.home.apps"]
        DEV["my.home.dev"]
        HOME_INFRA["my.home.infra"]
    end

    subgraph EXTERNAL_MODULES["External modules"]
        direction LR
        EXTERNAL_HM["home-manager"]
        EXTERNAL_SOPS["sops"]
        EXTERNAL_DISKO["disko"]
        EXTERNAL_IMPERMANENCE["impermanence"]
    end

    F["flake.nix<br/>composition root"]
    S["nixosConfigurations.HOSTNAME"]
    B["lib/<br/>optional system builders"]
    H["hosts/HOSTNAME/nixos/<br/>host-specific NixOS policy"]
    U["hosts/HOSTNAME/users/USER/<br/>NixOS account and Home Manager wiring"]
    UH["hosts/HOSTNAME/users/USER/home/<br/>user-specific Home Manager policy"]

    B --> F
    F -->|"nixosSystem, directly or through a builder"| S
    H --> S
    U --> H
    UH -->|"when USER is enabled"| U
    NIXOS -->|"default collection or selected modules"| S
    EXTERNAL_MODULES -->|"selected external modules"| S
    HOME -.->|"home-manager.sharedModules"| UH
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
