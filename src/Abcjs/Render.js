import abcjs from "abcjs";

export const renderAbcImpl = (selector) => (abc) => (params) => () =>
  abcjs.renderAbc(selector, abc, params);

export const parseOnlyImpl = (abc) => abcjs.parseOnly(abc);
