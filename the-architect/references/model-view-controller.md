# Model-View-Controller

MVC separates an interactive program into the state users care about, what shows that state, and what changes it. It is a general approach, not a single rigid pattern; most disagreements are about which variant is meant.

## Roles

| Part       | Responsibility                                                    | Must not                                 |
| ---------- | ----------------------------------------------------------------- | ---------------------------------------- |
| Model      | Holds state and the rules that act on it; announces its changes   | Know any concrete view or widget         |
| View       | Renders (part of) the model; one model can have several views     | Hold business rules or mutate the model  |
| Controller | Turns user input into model changes; mediates and validates input | Become a god class steering every object |

Slogan: smart models, thin controllers, dumb views.

Mnemonic: view = the user's eyes, controller = hands, model = mind. Reenskaug counted a fourth object, the user, who holds several views of the model at once; that is why view and controller are factored apart. Adele Goldberg framed it from the input side instead: people operate computers differently (accessibility, keyboard vs pointer vs voice), so separate the controls from the views and let the right controls be chosen per user.

## The mechanism: Observer

The model notifies attached views of change; views pull the values they need. Without notification you are left with input-process-output plus setters and objects poking inside each other. Direct calls are an acceptable simplification when only one view exists.

```text
user input -> Controller -> Model.update()
                              |  changed notification
                              v
                       View(s) re-read Model and redraw
```

## Original Smalltalk-80 MVC

Reenskaug sketched it at Xerox PARC in 1978-79 (first as Thing-Model-View-Editor); Smalltalk-80 shipped it as the framework for every window.

| Piece        | Smalltalk-80 detail                                                                                            |
| ------------ | -------------------------------------------------------------------------------------------------------------- |
| Model        | Any object. `Object` implements the dependents protocol, so no base class or interface is needed               |
| Notification | Model runs `self changed: #aspect`; each dependent receives `update: #aspect` and decides what to redraw       |
| Wiring       | `model addDependent: view`; a view knows exactly one model and one controller, a controller one model and view |
| View         | `displayView` / `displayOn:` draw within a display box; views nest as superview / subviews                     |
| Controller   | Owns input for its view. Control is granted to the controller whose view contains the cursor                   |
| Control loop | Active controller loops `isControlActive` -> `controlActivity`, polling mouse and keyboard; no event queue     |
| Scheduling   | A global controller manager hands control between top-level windows' controllers                               |

```smalltalk
"Model: announces, never references a view"
Counter >> increment
    count := count + 1.
    self changed: #count

"View: pulls on update"
CounterView >> update: aspect
    aspect == #count ifTrue: [self display]
```

What to keep from the original:

- The model is plain and view-ignorant; the dependents mechanism is the only link.
- Change notice carries an aspect, not data; views pull what they show.
- Input handling is its own object, so it can be swapped or faked.

Krasner and Pope's 1988 cookbook differs from both Reenskaug's notes and the Smalltalk-80 books. In their version a view covers any graphical concern, and a controller is a more abstract, mostly invisible input object that works with one or more views and exactly one model. Check which version a source means before you cite it.

Alan Kay later said the original motivation was a graphical interface for any object. Reenskaug framed it as letting users control a large, complex data set.

What later frameworks changed: widget toolkits own event dispatch (no polling controller), views and controllers merge, and pluggable views take aspect/selector parameters instead of subclassing. The Smalltalk language side is in the `smalltalk-pharo` skill.

Smalltalk's own evolution:

- MVC was an early design stated as object responsibilities and protocols (messages a view or controller must answer) rather than concrete classes. The dependents and `changed` broadcast mechanism was invented for it.
- Pluggable views (Smalltalk-80 R2, about 1983-84): generic text and list panes configured with many-argument constructors (menu, getter, setter selectors) replaced most hand-written view/controller pairs.
- VisualWorks (about 1991): small widgets (button, field, list), each a tiny MVC triad, built with a GUI painter. Widgets observe ValueModels (get/set plus Observer subject); aspect adaptors fit a domain object to a widget; an `ApplicationModel` class holds screen logic. Programmers stopped seeing MVC at all.
- Stepstone's Objective-C library (about 1987) already merged each view and controller into one class.

### How the roles drifted

| System           | Model                 | View                                      | Controller                                                      |
| ---------------- | --------------------- | ----------------------------------------- | --------------------------------------------------------------- |
| Smalltalk-80     | Any object you design | Draws the model; never handles input      | Handles input for one view and one model                        |
| WebObjects, 1996 | Typically a DB table  | A whole widget; does receive input        | Mediates between views and models, per app or per window        |
| Rails, 2004      | Typically a DB table  | HTML template                             | Method a router picks for a request (Fowler's input controller) |
| Django, 2005     | Typically a DB table  | Called a "template" (model-template-view) | Called a "view"                                                 |

Early web frameworks kept all three roles on the server and returned whole pages. Later ones run parts on the client and sync data over Ajax.

### Where the second "controller" came from

Smalltalk's controller is a narrow input handler: a subclass of `Controller` running one view's event loop. The "mediator between model and view" meaning came from elsewhere:

| Source                                     | Year  | Triad                                                                                          |
| ------------------------------------------ | ----- | ---------------------------------------------------------------------------------------------- |
| Coutaz, Presentation-Abstraction-Control   | 1987  | Presentation ≈ view + controller, abstraction ≈ model, control ≈ mediator                      |
| Jacobson, _OOSE_ (use-case analysis)       | 1992  | Interface, entity, and control objects; control holds use-case behaviour that fits neither one |
| Hendley and Smith, Interface-Control-Model | 1992  | Close to PAC                                                                                   |
| NeXT / OpenStep AppKit                     | 1990s | Called MVC, but the controller mediates between model and view                                 |

Reconciling view: both kinds of controller process change. On a stateful local GUI the work is capturing input; on a remote, stateless web request it is authenticating, parsing, validating, and routing.

### Two models, not one

Since Krasner and Pope, Smalltalk MVC usually had two models: the domain model and an application model in between (their inspector example: the inspected object is the real model, the `Inspector` the intermediary). VisualWorks reified it as `ApplicationModel`. An adaptor (a ValueModel, or a Swing component's model interface) is a third thing: it only fits one domain property to one widget, and the application model creates and binds it. PAC maps the same way: abstraction = domain model, control = application model.

### Four-layer architecture

Kyle Brown's pattern for client-server systems extends MVC with the missing outside-world layer:

| Layer             | Holds                                                                              |
| ----------------- | ---------------------------------------------------------------------------------- |
| View              | Windows, widgets, classic controllers; mostly generated by a window builder        |
| Application model | Mediates between screen widgets and domain objects; screen flow and navigation     |
| Domain model      | The objects from analysis: orders, employees, sensors                              |
| Infrastructure    | Connections outside the object world: SQL tables, terminals, serial ports, brokers |

The warning still applies: novices pile logic into the application model and leave an anaemic domain. The page names Cockburn's Hexagonal Architecture as a variation on the same idea; see [Ports and Adapters](ports-adapters.md).

## When it earns its place

The benefits LaLonde and Pugh list for Smalltalk-80 MVC are the test of whether you have it:

- Presentation independent of data: several live views on one model.
- Composable views: a view can be a subview of another.
- Switchable input: swap the controller at runtime.
- Input and output handled by separate objects.

Typical fits:

- Several views or input devices over one model (tree and list of the same data, GUI plus MIDI or script controller, VT-100 vs window).
- A model that must stay testable without a screen.
- It is weak for non-interactive code (a compiler, a batch report); plain input-process-output is enough there.

## Common confusions

| Confusion                         | Reality                                                                                                                           |
| --------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| "Controller" means two things     | Smalltalk: input handler tied to a view. Web: request handler / application controller (Fowler)                                   |
| Any three layers is MVC           | Three layers with no change notification is layered design, not MVC; the label is often stuck on spaghetti split into three piles |
| Views/models are freely swappable | Only if substitutes honour the exact same interface toward the controller                                                         |
| "Model" is the database table     | The model is behaviour plus state; a data-only bean forces logic into the controller                                              |
| Server-side web is MVC            | Approximates it; the request/response cycle has no live observer push                                                             |
| On-screen widgets are controllers | Often they are views; the real controllers are mouse and keyboard (blurred on touch UIs)                                          |

## Variants

| Variant                          | Difference                                                                                                                                         |
| -------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| Model-View-Presenter (Taligent)  | Presenter coordinates and wires objects; interactors map events to commands/selections on the model                                                |
| Presentation-Abstraction-Control | Hierarchy of agents; a mediator keeps view and model fully decoupled                                                                               |
| Application model (two models)   | A domain model plus a UI-state model (selection, edit buffers) between it and the view                                                             |
| Document-View (MFC)              | Document = model; frame/view merge view and controller                                                                                             |
| Model-Delegate (UI delegate)     | View and controller merged into one delegate over the model (Swing style)                                                                          |
| Morphic (Self, Squeak)           | Direct manipulation: on-screen objects draw themselves and handle input, no separate controller                                                    |
| Model-Pipe-View-Controller       | Pipes between model and view sort or filter per view near the model; a GUI model holds widget state; vetoers reject model changes (business rules) |

HMVC (recursive MVC) is a subset of PAC. Ralph Johnson's distinction: PAC structures GUIs in the large, MVC in the small. Controller state (a rubber band while dragging) can itself be observed and drawn by the view. Other descendants include model-view-adapter and MVVM. Fowler's [GUI Architectures](https://martinfowler.com/eaaDev/uiArchs.html) traces how they evolved.

## Testing

Driving the controller through the real view makes tests slow and coupled. Keep input handlers as separate classes, instantiate them with fakes, fire events directly, and assert on the model. Domain logic then needs no view at all.

## Relation to this skill

MVC sits on the delivery side of a boundary: views and controllers are adapters, the model is the policy they call. In a hexagonal layout the controller is an inbound adapter driving a use-case port. See [Ports and Adapters](ports-adapters.md). Origins in Smalltalk: see the `smalltalk-pharo` skill.

## Source

Paraphrased from Reenskaug's MVC notes (https://folk.universitetetioslo.no/trygver/themes/mvc/mvc-index.html), Krasner and Pope, "A Cookbook for Using the Model-View-Controller User Interface Paradigm in Smalltalk-80" (JOOP, 1988), the c2 wiki pages ModelViewController, ModelViewPresenter, ModelViewControllerHistory, WhatsaControllerAnyway, ModelModelViewController, FourLayerArchitecture, ModelPipeViewController, ModelDelegate, MorphicInterface, HierarchicalModelViewController and PresentationAbstractionControl (each at `https://wiki.c2.com/?<PageName>`), and Wikipedia's [Model–view–controller](https://en.wikipedia.org/wiki/Model%E2%80%93view%E2%80%93controller) with its sources: LaLonde and Pugh, _Inside Smalltalk_ (1991); Burbeck, _Applications Programming in Smalltalk-80: How to use MVC_ (1992); Fowler, _Patterns of Enterprise Application Architecture_ (2003).
