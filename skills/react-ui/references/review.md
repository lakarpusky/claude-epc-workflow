# Reviewing a React change

Where these changes usually go wrong and how to check it. The rules for writing the code are in `SKILL.md`. Add a line only for something a review really missed.

- **An effect with a request:** change its input twice before the first answer arrives. Find the line that drops the old answer.
- **An effect with a timer:** follow it when the work succeeds, when it fails and when the component goes away. It has to be cleared in all three.
- **A new dependency in an effect:** find everything that creates a new value for it. Router `location` objects change on every navigation, even to the same page.
- **A new field or option:** search its name in the code that builds the request and in the code that loads the data. If one is missing, it shows but isn't kept.
- **A field that depends on another:** check the first render, when the other one may not have a value yet, so it isn't cleared or disabled by mistake.
- **A handler such as `onClose`:** find every effect and button that calls it, not only the reported one.
- **A new size or wrapper on an element that owns drag or click listeners:** its active area changes too.
- **A style on a library component:** check if your class lands on the same element or on its parent, because the selector is different.
