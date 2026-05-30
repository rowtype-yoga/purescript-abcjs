export const requestMicImpl = () =>
  navigator.mediaDevices.getUserMedia({
    // autoGainControl would amplify quiet background noise up to note level,
    // defeating the loudness gate — keep raw levels so the gate is meaningful.
    audio: { autoGainControl: false, noiseSuppression: true, echoCancellation: false },
  });

export const newAudioContext = () =>
  new (window.AudioContext || window.webkitAudioContext)();

export const newAnalyserImpl = (ctx, stream, fftSize) => {
  const source = ctx.createMediaStreamSource(stream);
  const analyser = ctx.createAnalyser();
  analyser.fftSize = fftSize;
  source.connect(analyser);
  return analyser;
};

export const sampleRate = (ctx) => ctx.sampleRate;

export const newSamplesImpl = (length) => new Float32Array(length);

export const getFloatTimeDomainDataImpl = (analyser, samples) =>
  analyser.getFloatTimeDomainData(samples);

export const stopMicImpl = (stream, ctx) => {
  stream.getTracks().forEach((t) => t.stop());
  ctx.close();
};
