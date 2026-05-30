import abcjs from "abcjs";

export const renderAbcImpl = (mkClickListener, selector, abc, defaults, provided) => {
  const params = { ...defaults, ...provided };
  if (params.clickListener !== undefined)
    params.clickListener = mkClickListener(params.clickListener);
  return abcjs.renderAbc(selector, abc, params);
};

export const parseOnlyImpl = (abc) => abcjs.parseOnly(abc);
