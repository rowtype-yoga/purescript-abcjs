import abcjs from "abcjs";

export const newTimingCallbacksImpl = (visualObj) => (options) => () =>
  new abcjs.TimingCallbacks(visualObj, options);

export const startImpl = (tc) => () => tc.start();

export const stopImpl = (tc) => () => tc.stop();

export const pauseImpl = (tc) => () => tc.pause();

export const resetImpl = (tc) => () => tc.reset();

export const setProgressImpl = (percent) => (tc) => () => tc.setProgress(percent);
