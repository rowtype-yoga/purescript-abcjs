import { PitchDetector } from "pitchy";

export const startMicImpl = (onPitch) => () =>
  navigator.mediaDevices.getUserMedia({ audio: true }).then((stream) => {
    const ctx = new (window.AudioContext || window.webkitAudioContext)();
    const source = ctx.createMediaStreamSource(stream);
    const analyser = ctx.createAnalyser();
    analyser.fftSize = 2048;
    source.connect(analyser);

    const detector = PitchDetector.forFloat32Array(analyser.fftSize);
    const input = new Float32Array(detector.inputLength);
    let raf = 0;

    const loop = () => {
      analyser.getFloatTimeDomainData(input);
      const [frequency, clarity] = detector.findPitch(input, ctx.sampleRate);
      if (clarity > 0.9 && frequency > 0) {
        onPitch({ frequency, clarity })();
      }
      raf = requestAnimationFrame(loop);
    };
    raf = requestAnimationFrame(loop);

    return () => {
      cancelAnimationFrame(raf);
      stream.getTracks().forEach((t) => t.stop());
      ctx.close();
    };
  });
