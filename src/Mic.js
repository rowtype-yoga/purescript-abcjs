export const requestMicImpl = () =>
  navigator.mediaDevices.getUserMedia({ audio: true });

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
