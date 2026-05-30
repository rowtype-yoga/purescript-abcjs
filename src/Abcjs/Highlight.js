export const fadeFillImpl = (ms, color, el) => {
  el.style.transition = `fill ${ms}ms ease-in-out`;
  el.style.fill = color;
};
