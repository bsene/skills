# When Not to Write a Class

Source: Dave Thomas, "Start Writing Ruby (stop using classes)"
([San Francisco Ruby Conference 2025](https://www.youtube.com/watch?v=sjuCiIdMe_4),
[RubyConf Austria 2026](https://www.youtube.com/watch?v=hC943MiL0lg)). His argument: Ruby is
object-oriented, not class-oriented. The talk is deliberately provocative, so treat the table as review
questions, not as a ban on classes.

| Signal                                                            | Write instead                                                                                       |
| ----------------------------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| Only `self.` methods, never instantiated                          | A `module` with `extend self`                                                                       |
| One `perform`/`call`/`run`, constructor only stores its arguments | A module function taking those arguments                                                            |
| Unusable until a setter is called                                 | Pass the collaborator to the constructor or to each method                                          |
| Only holds data                                                   | A hash while exploring, then `Struct`, or `Data.define` (Ruby 3.2+) when it should be immutable     |
| Abstract base class used to share methods                         | A mixin; include only the capability needed (`ActiveModel::Validations`, `ActiveModel::Attributes`) |
| Named after a design pattern                                      | Check whether a block, module or duck typing already does the job                                   |

Keep the class when it creates several instances with their own state **and** every public method,
constructor included, leaves that state valid (the class invariant). Framework contracts also justify one:
an Active Job or an Active Record model has to be a class.

## Module instead of a static class

```ruby
module Luhn
  extend self

  def valid?(number)
    digits(number).each_with_index.sum { |d, i| i.odd? ? (d * 2).digits.sum : d } % 10 == 0
  end

  private

  def digits(number) = number.to_s.delete("^0-9").to_i.digits
end

Luhn.valid?("4539 1488 0343 6467") # => true
```

`private` works normally here. In a class, a bare `private` does not affect `def self.x`; you need
`private_class_method` or `class << self`. (The talk says such methods cannot be private; they can, with
those two forms.)

## Functions take the value, not the object

```ruby
def age_in_seconds(date_of_birth, now: Time.now) = (now - date_of_birth).to_i
```

It works for any source of a date and tests without building a `Person`. Small functions chained over plain
data give less coupling and easier debugging than state hidden in instances. Methods that only serve the
data itself, such as `to_s`, are fine inside a `Struct` block.

## Let the structure emerge

1. Start in one file, with longer functions than you would ship, while you are still finding the shape.
2. Split functions, then files, then modules when something starts to hurt.
3. Stay shallow: deep trees of tiny files and `A::B::C` namespaces cost more than they help.

In a Rails app, autoloading still requires file paths to match constant names; do not fight it.
