# C4 Model — Structurizr DSL Reference

## Workspace Skeleton

```
workspace "Name" "Description" {
  model {
    # define people, systems, containers, components here
  }
  views {
    # define which views to render
    styles {
      # visual styling rules
    }
  }
}
```

The parser reads line by line: put one statement per line, end the opening line with `{`, and give `}` its own line. `element "X" { shape Cylinder }` on one line, or `;` between statements, is a syntax error.

---

## Model Elements

### People and Systems

```
user = person "User" "Description"
admin = person "Admin" "Description"

sys = softwareSystem "System" "Description"
extSys = softwareSystem "External System" "Description" {
    tags "External"
}
```

### Containers (Level 2 — inside a softwareSystem block)

```
sys = softwareSystem "System" "Description" {
    web = container "Web App" "Description" "React"
    api = container "API" "Description" "Node.js Express"
    db = container "Database" "Description" "PostgreSQL" {
        tags "Database"
    }
    orders = container "orders queue" "Orders waiting to be processed" "RabbitMQ queue" {
        tags "Queue"
    }
}
```

### Components (Level 3 — inside a container block)

```
api = container "API" "Description" "Node.js" {
    controller = component "Controller" "Handles HTTP requests" "Express Router"
    service = component "Service" "Business logic" "TypeScript class"
    repo = component "Repository" "Data access" "TypeORM"
}
```

### Relationships

```
user -> sys "Places orders using"
web -> api "Calls" "JSON/HTTPS"
api -> db "Reads/writes" "SQL"
api -> orders "Sends new orders to" "AMQP"
controller -> service "Delegates to"
service -> repo "Loads and saves orders using"
```

Model each queue or topic as its own container, never the whole broker.

---

## View Types

The first quoted string of a view is its **key**, used for file names: only letters, digits, `_` and `-`, no spaces. Set it yourself, since generated keys can change. The second string is the description; use a `title` statement for the text readers see.

### System Landscape (enterprise / organisation-wide)

Spans every person and software system in the model. Unlike the levelled views, it takes **no** software-system scope argument — it covers the whole landscape.

```
views {
  systemLandscape "Landscape" {
    include *
    autoLayout
  }
}
```

No Mermaid C4 equivalent — use Structurizr for an organisation-wide view.

### System Context (Level 1)

```
views {
  systemContext sys "Context" "Description" {
    include *
    autoLayout
  }
}
```

### Container (Level 2)

```
views {
  container sys "Containers" "Description" {
    include *
    autoLayout lr
  }
}
```

Full signature: `autoLayout [tb|bt|lr|rl] [rankSeparation] [nodeSeparation]`
Directions: `tb` (top-bottom, default), `bt`, `lr` (left-right), `rl`. `rankSeparation` and `nodeSeparation` are optional integers (pixels).

### Component (Level 3)

```
views {
  component api "Components" "Description" {
    include *
    autoLayout
  }
}
```

### Dynamic (numbered interaction flow)

```
views {
  dynamic sys "Login" "Login flow" {
    user -> web "Opens browser"
    web -> api "POST /login"
    api -> db "SELECT user"
    autoLayout
  }
}
```

Every step is an instance of a relationship that already exists in the model, so `user -> web` must be declared there first. Prefix a step with `1:`, `2:`… to set the order explicitly. With scope `*` the view shows people and systems, with a container scope it shows components.

### Deployment (infrastructure)

Deployment grammar:

- `containerInstance <identifier> [deploymentGroups] [tags]` — instance of a defined container
- `softwareSystemInstance <identifier> [deploymentGroups] [tags]` — instance of a non-decomposed system (no containers)

> Fragment — the `web`, `api`, `db`, `email` elements referenced below must be defined elsewhere in the same `model { }` block; shown here for the deployment grammar only, not a standalone workspace.

```
model {
  prod = deploymentEnvironment "Production" {
    deploymentNode "AWS" {
      deploymentNode "ECS" "Container cluster" "Amazon ECS" {
        containerInstance web
        containerInstance api
      }
      deploymentNode "RDS" "Managed DB" "Amazon RDS" {
        containerInstance db
      }
      deploymentNode "SES" "Managed mail" "Amazon SES" {
        softwareSystemInstance email
      }
    }
  }
}
views {
  deployment * prod "Deployment" {
    include *
    autoLayout
  }
}
```

---

## Styles

Inside `views { styles { ... } }`:

```
styles {
  element "Person" {
    shape Person
    background "#08427b"
    color "#ffffff"
  }
  element "Database" {
    shape Cylinder
  }
  element "Queue" {
    shape Pipe
  }
  element "External" {
    background "#999999"
    color "#ffffff"
  }
  relationship "Relationship" {
    dashed false
    thickness 2
  }
}
```

Built-in shape names: `Box`, `RoundedBox`, `Circle`, `Ellipse`, `Hexagon`, `Diamond`, `Cylinder`, `Bucket`, `Pipe`, `Person`, `Robot`, `Folder`, `WebBrowser`, `Window`, `Terminal`, `Shell`, `MobileDevicePortrait`, `MobileDeviceLandscape`, `Component`

---

## Tags

Tags enable grouping and targeted styling:

```
db = container "Database" "Stores data" "PostgreSQL" {
    tags "Database" "Persistent"
}
# Then style by tag, in views > styles: element "Database"
```

Elements inherit a default tag matching their type (`Person`, `Software System`, `Container`, `Component`).

---

## Examples

### Level 1 — System Context

```
workspace "Online Banking" "System context view" {
  model {
    customer = person "Customer" "A bank customer with an account"
    banking = softwareSystem "Online Banking System" "Allows customers to view balances and make payments"
    email = softwareSystem "Email System" "Sends transactional emails" {
        tags "External"
    }
    mainframe = softwareSystem "Core Banking" "Stores account data and transactions" {
        tags "External"
    }

    customer -> banking "Views balances and makes payments using"
    banking -> email "Sends notifications using"
    banking -> mainframe "Reads and writes account data in"
  }
  views {
    systemContext banking "Context" {
      include *
      autoLayout
    }
    styles {
      element "External" {
        background "#999999"
        color "#ffffff"
      }
      element "Person" {
        shape Person
      }
    }
  }
}
```

### Level 2 — Container

```
workspace "Online Banking" "Container view" {
  model {
    customer = person "Customer" "A bank customer"
    mainframe = softwareSystem "Core Banking" "Legacy mainframe" {
        tags "External"
    }

    banking = softwareSystem "Online Banking System" "Online banking platform" {
      spa = container "Single-Page App" "Provides banking UI" "React"
      api = container "API Gateway" "Routes requests, handles auth" "Node.js Express"
      accounts = container "Accounts Service" "Manages account logic" "Java Spring Boot"
      db = container "Database" "Stores users and transactions" "PostgreSQL" {
          tags "Database"
      }
      payments = container "payments topic" "Payment events for other services" "RabbitMQ exchange" {
          tags "Queue"
      }
    }

    customer -> spa "Views balances and makes payments using" "HTTPS"
    spa -> api "Calls" "JSON/HTTPS"
    api -> accounts "Routes requests" "gRPC"
    accounts -> db "Reads/writes" "SQL"
    accounts -> payments "Publishes payment events to" "AMQP"
    accounts -> mainframe "Syncs account data" "XML/HTTPS"
  }
  views {
    container banking "Containers" {
      include *
      autoLayout lr
    }
    styles {
      element "Database" {
        shape Cylinder
      }
      element "Queue" {
        shape Pipe
      }
      element "External" {
        background "#999999"
        color "#ffffff"
      }
      element "Person" {
        shape Person
      }
    }
  }
}
```

### Level 3 — Component

```
workspace "Accounts Service" "Component view" {
  model {
    banking = softwareSystem "Online Banking System" "Online banking platform" {
      db = container "Database" "Stores users and transactions" "PostgreSQL" {
        tags "Database"
      }
      payments = container "payments topic" "Payment events for other services" "RabbitMQ exchange" {
        tags "Queue"
      }
      accounts = container "Accounts Service" "Manages account logic" "Java Spring Boot" {
        controller = component "Account Controller" "Handles HTTP requests" "Spring MVC"
        service = component "Account Service" "Business logic and validation" "Spring Bean"
        repo = component "Account Repository" "Data access layer" "Spring Data JPA"
        publisher = component "Event Publisher" "Publishes domain events" "Spring AMQP"
      }
    }

    controller -> service "Delegates to"
    service -> repo "Loads and saves accounts using"
    service -> publisher "Publishes events via"
    repo -> db "Reads/writes" "JDBC"
    publisher -> payments "Publishes payment events to" "AMQP"
  }
  views {
    component accounts "Components" {
      include *
      autoLayout
    }
    styles {
      element "Database" {
        shape Cylinder
      }
      element "Queue" {
        shape Pipe
      }
    }
  }
}
```

---

## CLI

Structurizr vNext is one tool with subcommands (`local`, `server`, `playground`, `export`, `validate`, `push`, `pull`, …). Official docs: [docs.structurizr.com](https://docs.structurizr.com/). Run it as either:

- `java -jar structurizr.war <command> …` — needs Java 21; `curl -O https://download.structurizr.com/structurizr.war`
- `docker run -it --rm -v "$PWD":/usr/local/structurizr structurizr/structurizr <command> …`

End of life, never emit: `structurizr.sh`, `structurizr-cli`, `structurizr/cli`, `structurizr/lite` (Lite → `local`, CLI → `export`/`push`/`pull`, on-premises → `server`). All commands are free except `server` from prebuilt binaries, which needs a license.

Flags are long-form only (`-workspace`, `-format`, `-output`).

### Validate and inspect

```bash
java -jar structurizr.war validate -workspace workspace.dsl
java -jar structurizr.war inspect -workspace workspace.dsl -severity error,warning
```

`validate` checks the syntax. `inspect` reports modelling problems such as missing descriptions or technologies, and its exit code reflects the violations. It also flags missing docs and decisions, so treat its output as advice, not as a gate.

### Export

Formats: `plantuml` (= `plantuml/structurizr`), `plantuml/c4plantuml`, `mermaid`, `websequencediagrams` (dynamic views), `static` (HTML site), `json`, `theme`, `png`, `svg`. `d2`, `dot` and `ilograph` are not in the vNext list.

`png`/`svg` use a headless browser and need a build that includes Playwright: the versioned `structurizr-<version>-playwright.war` or the `structurizr/structurizr:<version>-playwright` image, listed on the [binaries page](https://docs.structurizr.com/binaries). The default `.war` and `latest` image cannot do it: export PlantUML or Mermaid and render with that tool. Structurizr's Mermaid export needs `"securityLevel": "loose"` to render correctly.

```bash
java -jar structurizr.war export -workspace workspace.dsl -format plantuml -output out
java -jar structurizr.war export -workspace workspace.dsl -format plantuml/c4plantuml -output out
java -jar structurizr.war export -workspace workspace.dsl -format mermaid -output out
```

`plantuml/c4plantuml` emits C4-PlantUML; since C4-PlantUML v2.14.0 (bundled with PlantUML) add `!NEW_C4_STYLE=1` for the new visual style.

### Docker (no Java)

`latest` is a hardened image. If it reports that the mounted directory is not writable, use the `<version>-noble` tag.

```bash
docker run --rm -v "$PWD":/usr/local/structurizr structurizr/structurizr \
  validate -workspace workspace.dsl

docker run --rm -v "$PWD":/usr/local/structurizr structurizr/structurizr \
  export -workspace workspace.dsl -format mermaid -output out

docker run -it --rm -p 8080:8080 -v "$PWD":/usr/local/structurizr structurizr/structurizr local
```

`local` loads `workspace.dsl` (then `workspace.json`) from the mounted directory; browse `http://localhost:8080`. No install at all: [playground.structurizr.com](https://playground.structurizr.com/), or `structurizr/structurizr playground` locally.

---

## Mermaid vs Structurizr — When to Use

| Need                                | Use                                                 |
| ----------------------------------- | --------------------------------------------------- |
| Quick inline preview in chat        | Mermaid                                             |
| Export PNG/SVG for docs/wiki        | Structurizr                                         |
| Multiple views from one model       | Structurizr                                         |
| Organisation-wide system landscape  | Structurizr (no Mermaid C4 equivalent)              |
| Dynamic / numbered interaction flow | Structurizr `dynamic`; `C4Dynamic` numbers by order |
| Deployment / infrastructure view    | Structurizr (Mermaid `C4Deployment` is limited)     |
| Class/method level detail (Level 4) | Mermaid `classDiagram` — no Structurizr equivalent  |
| No tooling available                | Mermaid                                             |
