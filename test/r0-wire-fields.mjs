// The field accessors the wire arms (test/r0-wire*.mjs) read a compiled
// constructor's fields through, in declaration order. A PureScript
// constructor of n fields holds them as `value0` .. `value(n-1)`;
// `armOf` (test/r0-wire.mjs) checks that the value holds exactly as many
// fields as its arm reads, so a field added to a constructor fails
// loudly instead of being dropped.
export const none = () => [];
export const one = value => [value.value0];
export const two = value => [value.value0, value.value1];
export const three = value => [value.value0, value.value1, value.value2];
export const six = value => [value.value0, value.value1, value.value2,
  value.value3, value.value4, value.value5];
