import abcjs from "abcjs";

export const newTimingCallbacksImpl = (mkEffectFn1, mkEffectFn3, visualObj, provided) => {
  const options = {};
  if (provided.qpm !== undefined) options.qpm = provided.qpm;
  if (provided.eventCallback !== undefined) options.eventCallback = mkEffectFn1(provided.eventCallback);
  if (provided.beatCallback !== undefined) options.beatCallback = mkEffectFn3(provided.beatCallback);
  return new abcjs.TimingCallbacks(visualObj, options);
};

export const startImpl = (tc) => tc.start();

export const stopImpl = (tc) => tc.stop();

export const pauseImpl = (tc) => tc.pause();

export const resetImpl = (tc) => tc.reset();

export const setProgressImpl = (percent, tc) => tc.setProgress(percent);
