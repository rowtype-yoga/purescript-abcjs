import abcjs from "abcjs";

export const supportsAudio = () => abcjs.synth.supportsAudio();

export const newSynthController = () => new abcjs.synth.SynthController();

export const playEventImpl = (notes, millisecondsPerMeasure) =>
  abcjs.synth.playEvent(notes, [], millisecondsPerMeasure);

export const loadImpl = (mkEffectFn1, mkEffectFn3, selector, cursor, options, controller) => {
  const cursorControl = {};
  if (cursor.onStart !== undefined) cursorControl.onStart = cursor.onStart;
  if (cursor.onEvent !== undefined) cursorControl.onEvent = mkEffectFn1(cursor.onEvent);
  if (cursor.onBeat !== undefined) cursorControl.onBeat = mkEffectFn3(cursor.onBeat);
  if (cursor.onFinished !== undefined) cursorControl.onFinished = cursor.onFinished;
  controller.load(selector, cursorControl, options);
};

export const setTuneImpl = (tune, userAction, controller) =>
  controller.setTune(tune, userAction);

export const playImpl = (controller) => controller.play();

export const pauseImpl = (controller) => controller.pause();

export const restartImpl = (controller) => controller.restart();

export const seekSecondsImpl = (seconds, controller) =>
  controller.seek(seconds, "seconds");

export const seekBeatsImpl = (beats, controller) => controller.seek(beats, "beats");

export const seekFractionImpl = (fraction, controller) =>
  controller.seek(fraction, "percent");

export const downloadImpl = (fileName, controller) => controller.download(fileName);

export const setWarpImpl = (percent, controller) => controller.setWarp(percent);

export const toggleLoopImpl = (controller) => controller.toggleLoop();
