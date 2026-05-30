import abcjs from "abcjs";

export const supportsAudio = () => abcjs.synth.supportsAudio();

export const newSynthController = () => new abcjs.synth.SynthController();

export const loadImpl = (selector) => (cursorControl) => (options) => (controller) => () =>
  controller.load(selector, cursorControl, options);

export const setTuneImpl = (tune) => (userAction) => (controller) => () =>
  controller.setTune(tune, userAction);

export const playImpl = (controller) => () => controller.play();

export const pauseImpl = (controller) => () => controller.pause();

export const restartImpl = (controller) => () => controller.restart();

export const seekSecondsImpl = (seconds) => (controller) => () =>
  controller.seek(seconds, "seconds");

export const setWarpImpl = (percent) => (controller) => () =>
  controller.setWarp(percent);

export const toggleLoopImpl = (controller) => () => controller.toggleLoop();
