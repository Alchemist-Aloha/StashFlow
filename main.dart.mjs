// Compiles a dart2wasm-generated main module from `source` which can then
// be instantiated via the `instantiate` method.
//
// `source` needs to be a `Response` object (or promise thereof) e.g. created
// via the `fetch()` JS API.
export async function compileStreaming(source) {
  const builtins = {builtins: ['js-string'], importedStringConstants: ''};
  return new CompiledApp(
      await _compileStreaming(source, builtins), builtins);
}

// Compiles a dart2wasm-generated wasm module from `bytes` which is then
// instantiable via the `instantiate` method.
export async function compile(bytes) {
  const builtins = {builtins: ['js-string'], importedStringConstants: ''};
  return new CompiledApp(await WebAssembly.compile(bytes, builtins), builtins);
}

let _isCompileStreamingSupported;
async function _compileStreaming(source, builtins) {
  _isCompileStreamingSupported ??= WebAssembly.compileStreaming(
    new Response(
      new Uint8Array([0,97,115,109,1,0,0,0,1,4,1,96,0,0,2,23,1,14,119,97,115,109,58,106,115,45,115,116,114,105,110,103,4,99,97,115,116,0,0]),
      {headers: {'Content-Type': 'application/wasm'}},
    ),
    builtins,
  ).then(() => false, (e) => e instanceof WebAssembly.CompileError);
  if (await _isCompileStreamingSupported) {
    return WebAssembly.compileStreaming(source, builtins);
  }
  return WebAssembly.compile(await (await source).arrayBuffer(), builtins);
}

class CompiledApp {
  constructor(module, builtins) {
    this.module = module;
    this.builtins = builtins;
  }

  // The second argument is an options object containing:
  // `loadDeferredModules` is a JS function that takes an array of module names
  //   matching wasm files produced by the dart2wasm compiler. It also takes a
  //   callback that should be invoked for each loaded module with 2 arguments:
  //   (1) the module name, (2) the loaded module in a format supported by
  //   `WebAssembly.compile` or `WebAssembly.compileStreaming`. The callback
  //   returns a Promise that resolves when the module is instantiated.
  //   loadDeferredModules should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  // `loadDeferredId` is a JS function that takes load ID produced by the
  //   compiler when the `use-load-ids` option is passed. Each load ID maps to
  //   one or more wasm files as specified in the emitted JSON file. It also
  //   takes a callback that should be invoked for each loaded module with 2
  //   arguments: (1) the module name, (2) the loaded module in a format
  //   supported by `WebAssembly.compile` or `WebAssembly.compileStreaming`.
  //   The callback returns a Promise that resolves when the module is
  //   instantiated.
  //   loadDeferredId should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  async instantiate(additionalImports, {loadDeferredModules, loadDeferredId} = {}) {
    let dartInstance;

    // Prints to the console
    function printToConsole(value) {
      if (typeof dartPrint == "function") {
        dartPrint(value);
        return;
      }
      if (typeof console == "object" && typeof console.log != "undefined") {
        console.log(value);
        return;
      }
      if (typeof print == "function") {
        print(value);
        return;
      }

      throw "Unable to print message: " + value;
    }

    // A special symbol attached to functions that wrap Dart functions.
    const jsWrappedDartFunctionSymbol = Symbol("JSWrappedDartFunction");

    function finalizeWrapper(dartFunction, wrapped) {
      wrapped.dartFunction = dartFunction;
      wrapped[jsWrappedDartFunctionSymbol] = true;
      return wrapped;
    }

    // Imports
    const dart2wasm = {
            AB: b => !!b,
      AC: Function.prototype.call.bind(DataView.prototype.setInt16),
      AD: x0 => x0.height,
      AE: x0 => x0.computedStyleMap(),
      AF: x0 => x0.clientX,
      AG: (x0,x1) => x0.getAll(x1),
      AH: () => globalThis.Intl,
      AI: x0 => x0.data,
      AJ: (x0,x1) => x0.get(x1),
      AK: x0 => x0.pause(),
      AL: x0 => x0.remove(),
      AM: x0 => x0.naturalWidth,
      AN: x0 => x0.vendor,
      AO: (x0,x1) => x0.share(x1),
      AP: (x0,x1) => x0.setPositionState(x1),
      B: s => printToConsole(s),
      BB: () => globalThis.document,
      BC: Function.prototype.call.bind(DataView.prototype.setUint16),
      BD: x0 => x0.width,
      BE: (x0,x1) => x0.get(x1),
      BF: x0 => x0.changedTouches,
      BG: x0 => x0.value,
      BH: (x0,x1) => x0.segment(x1),
      BI: (x0,x1) => x0.removeAttribute(x1),
      BJ: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2) { return wasmFunction(f,arguments.length,x0,x1,x2) }),
      BK: (x0,x1) => x0.append(x1),
      BL: (x0,x1) => { x0.currentTime = x1 },
      BM: (x0,x1) => { x0.src = x1 },
      BN: x0 => x0.decode(),
      BO: (x0,x1,x2,x3) => x0.open(x1,x2,x3),
      BP: x0 => x0.seekTime,
      C: Function.prototype.call.bind(Number.prototype.toString),
      CB: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      CC: Function.prototype.call.bind(DataView.prototype.setUint8),
      CD: x0 => x0.screen,
      CE: (o, p) => p in o,
      CF: x0 => x0.key,
      CG: x0 => x0.openCursor(),
      CH: x0 => x0.index,
      CI: (x0,x1) => { x0.value = x1 },
      CJ: (x0,x1) => x0.forEach(x1),
      CK: (x0,x1) => x0.append(x1),
      CL: (o, p) => delete o[p],
      CM: x0 => x0.displayHeight,
      CN: (x0,x1,x2,x3) => x0.open(x1,x2,x3),
      CO: (o, a) => o + a,
      CP: (x0,x1) => { x0.playbackState = x1 },
      D: Function.prototype.call.bind(BigInt.prototype.toString),
      DB: (x0,x1) => x0.focus(x1),
      DC: Function.prototype.call.bind(DataView.prototype.setInt8),
      DD: o => {
        if (o === null || o === undefined) return 0;
        if (typeof(o) === 'string') return 1;
        return 2;
      },
      DE: (x0,x1) => { x0.textContent = x1 },
      DF: x0 => x0.identifier,
      DG: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      DH: x0 => x0.next(),
      DI: (x0,x1) => { x0.value = x1 },
      DJ: x0 => x0.name,
      DK: (x0,x1) => x0.createElement(x1),
      DL: (a, l) => a.length = l,
      DM: x0 => x0.displayWidth,
      DN: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      DO: x0 => x0.children,
      DP: x0 => x0.extraAssets,
      E: (exn) => {
        let stackString = exn.toString();
        let frames = stackString.split('\n');
        let drop = 4;
        if (frames[0].startsWith('Error')) {
            drop += 1;
        }
        return frames.slice(drop).join('\n');
      },
      EB: () => ({}),
      EC: Function.prototype.call.bind(DataView.prototype.getInt8),
      ED: x0 => x0.tabIndex,
      EE: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      EF: x0 => x0.touches,
      EG: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      EH: x0 => x0.value,
      EI: x0 => x0.value,
      EJ: x0 => x0.statusText,
      EK: x0 => x0.head,
      EL: (a, s, e) => a.slice(s, e),
      EM: x0 => x0.duration,
      EN: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      EO: (x0,x1) => { x0.display = x1 },
      EP: x0 => x0.fontManifest,
      F: () => new Error().stack,
      FB: (o, p, v) => o[p] = v,
      FC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      FD: (x0,x1) => x0.contains(x1),
      FE: x0 => x0.matches,
      FF: x0 => x0.pressure,
      FG: (x0,x1) => { x0.onerror = x1 },
      FH: x0 => x0.done,
      FI: x0 => x0.selectionDirection,
      FJ: x0 => x0.url,
      FK: () => globalThis.document,
      FL: x0 => x0.requestFullscreen(),
      FM: (x0,x1) => ({frameIndex: x0,completeFramesOnly: x1}),
      FN: x0 => x0.send(),
      FO: x0 => ({files: x0}),
      FP: x0 => x0.assetManifest,
      G: s => JSON.stringify(s),
      GB: () => [],
      GC: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      GD: x0 => x0.activeElement,
      GE: (x0,x1) => x0.matchMedia(x1),
      GF: x0 => x0.tiltY,
      GG: x0 => x0.error,
      GH: (o, m, a) => o[m].apply(o, a),
      GI: x0 => x0.selectionStart,
      GJ: x0 => x0.status,
      GK: (x0,x1) => { x0.src = x1 },
      GL: x0 => x0.documentElement,
      GM: (x0,x1) => x0.decode(x1),
      GN: x0 => x0.status,
      GO: () => ({}),
      GP: x0 => x0.buildConfig,
      H: Function.prototype.call.bind(Number.prototype.toString),
      HB: (a, i) => a.push(i),
      HC: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      HD: x0 => x0.parentNode,
      HE: x0 => x0.matches,
      HF: x0 => x0.tiltX,
      HG: (x0,x1) => { x0.onsuccess = x1 },
      HH: x0 => x0.iterator,
      HI: x0 => x0.selectionEnd,
      HJ: x0 => x0.getReader(),
      HK: (x0,x1) => { x0.type = x1 },
      HL: () => globalThis.document,
      HM: x0 => x0.image,
      HN: x0 => x0.response,
      HO: (x0,x1,x2) => new File(x0,x1,x2),
      HP: x0 => x0.length,
      I: Function.prototype.call.bind(String.prototype.indexOf),
      IB: x0 => new Int8Array(x0),
      IC: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      ID: x0 => x0.tagName,
      IE: o => typeof o === 'function' && o[jsWrappedDartFunctionSymbol] === true,
      IF: x0 => x0.pointerType,
      IG: x0 => x0.continue(),
      IH: () => globalThis.Symbol,
      II: x0 => x0.value,
      IJ: x0 => x0.read(),
      IK: (x0,x1) => { x0.charset = x1 },
      IL: x0 => x0.exitFullscreen(),
      IM: x0 => x0.close(),
      IN: (x0,x1,x2) => x0.setRequestHeader(x1,x2),
      IO: (x0,x1) => { x0.type = x1 },
      IP: x0 => x0.getReader(),
      J: (s, p, i) => s.lastIndexOf(p, i),
      JB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI8ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      JC: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      JD: x0 => x0.target,
      JE: f => f.dartFunction,
      JF: x0 => x0.pointerId,
      JG: x0 => x0.result,
      JH: (x0,x1) => new Intl.Segmenter(x0,x1),
      JI: x0 => x0.selectionDirection,
      JJ: x0 => x0.value,
      JK: (x0,x1) => { x0.async = x1 },
      JL: x0 => x0.fullscreenElement,
      JM: (x0,x1,x2,x3,x4) => ({type: x0,data: x1,premultiplyAlpha: x2,colorSpaceConversion: x3,preferAnimation: x4}),
      JN: (x0,x1) => { x0.responseType = x1 },
      JO: x0 => x0.baseURI,
      JP: x0 => x0.value,
      K: o => o,
      KB: x0 => new Uint8Array(x0),
      KC: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      KD: x0 => x0.clientY,
      KE: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      KF: x0 => x0.getCoalescedEvents(),
      KG: x0 => x0.target,
      KH: x0 => x0.Segmenter,
      KI: x0 => x0.selectionStart,
      KJ: x0 => x0.done,
      KK: x0 => x0.message,
      KL: (x0,x1) => x0.createElement(x1),
      KM: x0 => new window.ImageDecoder(x0),
      KN: () => new XMLHttpRequest(),
      KO: x0 => x0.document,
      KP: x0 => x0.done,
      L: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'number') return 1;
        return 2;
      },
      LB: x0 => new Uint8ClampedArray(x0),
      LC: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      LD: x0 => x0.clientX,
      LE: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      LF: s => s.trimLeft(),
      LG: (x0,x1) => x0.getAllKeys(x1),
      LH: x0 => x0.buffer,
      LI: x0 => x0.selectionEnd,
      LJ: x0 => x0.cancel(),
      LK: x0 => x0.error,
      LL: (x0,x1) => x0.append(x1),
      LM: x0 => x0.name,
      LN: (x0,x1,x2) => x0.insertBefore(x1,x2),
      LO: (x0,x1) => x0.getRandomValues(x1),
      LP: x0 => x0.read(),
      M: x0 => x0.index,
      MB: x0 => new Int16Array(x0),
      MC: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      MD: (x0,x1,x2) => x0.addEventListener(x1,x2),
      ME: (p, s, f) => p.then(s, (e) => f(e, e === undefined)),
      MF: s => s.toUpperCase(),
      MG: x0 => x0.key,
      MH: x0 => x0.wasmMemory,
      MI: (x0,x1) => { x0.name = x1 },
      MJ: x0 => x0.body,
      MK: x0 => x0.playbackRate,
      ML: (x0,x1,x2) => x0.insertRule(x1,x2),
      MM: x0 => x0.repetitionCount,
      MN: x0 => x0.id,
      MO: (x0,x1,x2,x3) => x0.encrypt(x1,x2,x3),
      MP: x0 => x0.body,
      N: o => String(o),
      NB: x0 => new Uint16Array(x0),
      NC: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      ND: (x0,x1,x2) => x0.setAttribute(x1,x2),
      NE: (o, i) => o[i],
      NF: x0 => x0.pop(),
      NG: (o, t) => typeof o === t,
      NH: () => globalThis.window._flutter_skwasmInstance,
      NI: (x0,x1) => { x0.placeholder = x1 },
      NJ: x0 => x0.headers,
      NK: x0 => x0.volume,
      NL: (x0,x1) => x0.add(x1),
      NM: x0 => x0.frameCount,
      NN: x0 => x0.offsetHeight,
      NO: x0 => x0.sessionStorage,
      NP: (x0,x1) => new OffscreenCanvas(x0,x1),
      O: o => o === undefined,
      OB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI16ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      OC: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      OD: (x0,x1) => x0.closest(x1),
      OE: o => o.length,
      OF: x0 => x0.flags,
      OG: x0 => x0.clear(),
      OH: () => new TextDecoder(),
      OI: (x0,x1) => { x0.autocomplete = x1 },
      OJ: x0 => x0.signal,
      OK: (x0,x1) => x0.end(x1),
      OL: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      OM: x0 => x0.selectedTrack,
      ON: x0 => x0.offsetWidth,
      OO: x0 => x0.subtle,
      OP: x0 => x0.assetBase,
      P: (x0,x1) => x0.exec(x1),
      PB: x0 => new Int32Array(x0),
      PC: (x0,x1) => x0.querySelector(x1),
      PD: (ms, c) =>
      setTimeout(() => dartInstance.exports.$invokeCallback(c),ms),
      PE: o => {
        if (o === undefined) return 1;
        var type = typeof o;
        if (type === 'boolean') return 2;
        if (type === 'number') return 3;
        if (type === 'string') return 4;
        if (o instanceof Array) return 5;
        if (ArrayBuffer.isView(o)) {
          if (o instanceof Int8Array) return 6;
          if (o instanceof Uint8Array) return 7;
          if (o instanceof Uint8ClampedArray) return 8;
          if (o instanceof Int16Array) return 9;
          if (o instanceof Uint16Array) return 10;
          if (o instanceof Int32Array) return 11;
          if (o instanceof Uint32Array) return 12;
          if (o instanceof Float32Array) return 13;
          if (o instanceof Float64Array) return 14;
          if (o instanceof DataView) return 15;
        }
        if (o instanceof ArrayBuffer) return 16;
        // Feature check for `SharedArrayBuffer` before doing a type-check.
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
            return 17;
        }
        if (o instanceof Promise) return 18;
        return 19;
      },
      PF: (a, s) => a.join(s),
      PG: x0 => x0.abort(),
      PH: (map, o, v) => map.set(o, v),
      PI: (x0,x1) => { x0.type = x1 },
      PJ: x0 => x0.abort(),
      PK: x0 => x0.length,
      PL: (x0,x1,x2) => x0.addEventListener(x1,x2),
      PM: x0 => x0.completed,
      PN: x0 => x0.stopPropagation(),
      PO: (x0,x1,x2,x3,x4,x5,x6,x7) => x0.unwrapKey(x1,x2,x3,x4,x5,x6,x7),
      PP: x0 => x0.loader,
      Q: (x0,x1) => { x0.lastIndex = x1 },
      QB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      QC: (x0,x1) => x0.item(x1),
      QD: (handle) => clearTimeout(handle),
      QE: x0 => x0.language,
      QF: (x0,x1) => x0.error(x1),
      QG: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      QH: (map, o) => map.get(o),
      QI: (x0,x1) => { x0.name = x1 },
      QJ: x0 => new WeakRef(x0),
      QK: x0 => x0.buffered,
      QL: x0 => x0.preventDefault(),
      QM: x0 => x0.ready,
      QN: x0 => x0.disabled,
      QO: (x0,x1,x2,x3,x4,x5) => x0.importKey(x1,x2,x3,x4,x5),
      QP: () => globalThis._flutter,
      R: o => o,
      RB: x0 => new Uint32Array(x0),
      RC: x0 => x0.length,
      RD: x0 => x0.maxTouchPoints,
      RE: (x0,x1,x2,x3) => x0.register(x1,x2,x3),
      RF: () => globalThis.console,
      RG: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      RH: () => new WeakMap(),
      RI: (x0,x1) => { x0.placeholder = x1 },
      RJ: x0 => x0.deref(),
      RK: x0 => x0.duration,
      RL: x0 => x0.createRange(),
      RM: x0 => x0.tracks,
      RN: (x0,x1) => { x0.min = x1 },
      RO: (x0,x1,x2,x3) => x0.generateKey(x1,x2,x3),
      S: (s, m) => {
        try {
          return new RegExp(s, m);
        } catch (e) {
          return String(e);
        }
      },
      SB: x0 => new Float32Array(x0),
      SC: (x0,x1) => x0.querySelectorAll(x1),
      SD: x0 => x0.platform,
      SE: () => globalThis.window.FinalizationRegistry,
      SF: s => s.trimRight(),
      SG: (x0,x1) => { x0.onabort = x1 },
      SH: Function.prototype.call.bind(DataView.prototype.getBigInt64),
      SI: (x0,x1) => { x0.scrollTop = x1 },
      SJ: () => globalThis.WeakRef,
      SK: x0 => x0.play(),
      SL: (x0,x1) => x0.selectNode(x1),
      SM: () => globalThis.window.ImageDecoder,
      SN: (x0,x1) => { x0.max = x1 },
      SO: (x0,x1,x2,x3,x4) => x0.wrapKey(x1,x2,x3,x4),
      T: o => o instanceof RegExp,
      TB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      TC: (x0,x1) => x0.getAttribute(x1),
      TD: s => new Date(s * 1000).getTimezoneOffset() * 60,
      TE: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      TF: x0 => x0.blur(),
      TG: x0 => x0.error,
      TH: Function.prototype.call.bind(DataView.prototype.setBigInt64),
      TI: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      TJ: () => new XMLHttpRequest(),
      TK: x0 => x0.message,
      TL: x0 => x0.getSelection(),
      TM: x0 => ({type: x0}),
      TN: (x0,x1) => { x0.disabled = x1 },
      TO: (x0,x1,x2) => x0.exportKey(x1,x2),
      U: (string, times) => string.repeat(times),
      UB: x0 => new Float64Array(x0),
      UC: x0 => x0.remove(),
      UD: Date.now,
      UE: x0 => new window.FinalizationRegistry(x0),
      UF: x0 => x0.button,
      UG: (x0,x1) => { x0.oncomplete = x1 },
      UH: (o, start, length) => new BigInt64Array(o.buffer, o.byteOffset + start, length),
      UI: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      UJ: (x0,x1,x2) => x0.open(x1,x2),
      UK: () => new Hls(),
      UL: x0 => x0.removeAllRanges(),
      UM: (x0,x1) => new Blob(x0,x1),
      UN: (x0,x1) => { x0.scrollLeft = x1 },
      UO: x0 => x0.crypto,
      V: o => o,
      VB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF64ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      VC: (x0,x1) => x0.appendChild(x1),
      VD: (x0,x1) => x0.contains(x1),
      VE: (x0,x1) => x0.unregister(x1),
      VF: (x0,x1) => x0.prepend(x1),
      VG: (x0,x1) => x0.delete(x1),
      VH: (a, i) => a.splice(i, 1),
      VI: s => {
        if (/[[\]{}()*+?.\\^$|]/.test(s)) {
            s = s.replace(/[[\]{}()*+?.\\^$|]/g, '\\$&');
        }
        return s;
      },
      VJ: (x0,x1) => x0.send(x1),
      VK: (x0,x1) => x0.loadSource(x1),
      VL: (x0,x1) => x0.addRange(x1),
      VM: x0 => globalThis.createImageBitmap(x0),
      VN: (x0,x1) => { x0.spellcheck = x1 },
      VO: x0 => x0.isSecureContext,
      W: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'boolean') return 1;
        return 2;
      },
      WB: x0 => new ArrayBuffer(x0),
      WC: (x0,x1) => x0.append(x1),
      WD: (decoder, codeUnits) => decoder.decode(codeUnits),
      WE: x0 => x0.preventDefault(),
      WF: x0 => x0.parentElement,
      WG: (x0,x1,x2) => x0.put(x1,x2),
      WH: a => a.pop(),
      WI: x0 => x0.keyCode,
      WJ: x0 => x0.send(),
      WK: (x0,x1) => x0.attachMedia(x1),
      WL: () => globalThis.window,
      WM: (x0,x1) => new OffscreenCanvas(x0,x1),
      WN: (x0,x1) => { x0.disabled = x1 },
      WO: (x0,x1,x2,x3) => x0.decrypt(x1,x2,x3),
      X: x0 => x0.dotAll,
      XB: (x0,x1,x2) => new Uint8Array(x0,x1,x2),
      XC: (x0,x1,x2,x3) => x0.setProperty(x1,x2,x3),
      XD: () => new TextDecoder("utf-8", {fatal: true}),
      XE: x0 => x0.parent,
      XF: x0 => x0.innerHeight,
      XG: x0 => x0.transaction,
      XH: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmF32ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      XI: (x0,x1) => x0.scrollIntoView(x1),
      XJ: x0 => x0.abort(),
      XK: (x0,x1) => { x0.src = x1 },
      XL: (x0,x1) => { x0.innerText = x1 },
      XM: (x0,x1) => x0.getContext(x1),
      XN: (x0,x1) => x0.removeItem(x1),
      XO: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      Y: x0 => x0.unicode,
      YB: (x0,x1,x2) => new DataView(x0,x1,x2),
      YC: x0 => x0.style,
      YD: () => new TextDecoder("utf-8", {fatal: false}),
      YE: x0 => x0.timeStamp,
      YF: x0 => x0.innerWidth,
      YG: (x0,x1) => x0.createObjectStore(x1),
      YH: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmF64ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      YI: x0 => x0.multiViewEnabled,
      YJ: x0 => x0.readyState,
      YK: (x0,x1) => x0.canPlayType(x1),
      YL: x0 => x0.offsetY,
      YM: (x0,x1,x2,x3) => x0.drawImage(x1,x2,x3),
      YN: (x0,x1) => x0.key(x1),
      YO: (x0,x1,x2) => x0.addEventListener(x1,x2),
      Z: x0 => x0.ignoreCase,
      ZB: (o, p) => o[p],
      ZC: x0 => x0.debugShowSemanticsNodes,
      ZD: (a, i, v) => a[i] = v,
      ZE: (x0,x1) => x0.hasAttribute(x1),
      ZF: x0 => x0.height,
      ZG: x0 => x0.version,
      ZH: x0 => x0.debugSkipFontRetryDelay,
      ZI: (x0,x1) => x0.replaceWith(x1),
      ZJ: x0 => x0.total,
      ZK: () => globalThis.Hls.isSupported(),
      ZL: x0 => x0.offsetX,
      ZM: (x0,x1,x2,x3,x4) => x0.getImageData(x1,x2,x3,x4),
      ZN: x0 => x0.length,
      ZO: x0 => x0.message,
      a: x0 => x0.multiline,
      aB: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      aC: (x0,x1) => x0.warn(x1),
      aD: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI8ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      aE: x0 => x0.type,
      aF: x0 => x0.width,
      aG: x0 => x0.objectStoreNames,
      aH: x0 => x0.status,
      aI: (x0,x1) => { x0.className = x1 },
      aJ: x0 => x0.loaded,
      aK: x0 => x0.userAgent,
      aL: x0 => x0.button,
      aM: x0 => x0.close(),
      aN: (x0,x1) => x0.getItem(x1),
      aO: x0 => x0.lastModified,
      b: (exn) => {
        if (exn instanceof Error) {
          return exn.stack;
        } else {
          return null;
        }
      },
      bB: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      bC: x0 => x0.console,
      bD: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI16ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      bE: (x0,x1) => x0.getModifierState(x1),
      bF: x0 => x0.clientHeight,
      bG: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      bH: (x0,x1,x2) => x0.set(x1,x2),
      bI: (x0,x1) => { x0.tabIndex = x1 },
      bJ: x0 => x0.upload,
      bK: x0 => x0.navigator,
      bL: x0 => x0.classList,
      bM: x0 => x0.data,
      bN: (x0,x1,x2,x3,x4,x5,x6,x7,x8,x9) => x0.drawImage(x1,x2,x3,x4,x5,x6,x7,x8,x9),
      bO: x0 => x0.size,
      c: (c) =>
      queueMicrotask(() => dartInstance.exports.$invokeCallback(c)),
      cB: o => o.byteOffset,
      cC: () => globalThis.window,
      cD: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI32ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      cE: x0 => x0.buttons,
      cF: x0 => x0.clientWidth,
      cG: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      cH: x0 => x0.arrayBuffer(),
      cI: (x0,x1) => { x0.action = x1 },
      cJ: x0 => x0.responseURL,
      cK: (x0,x1) => { x0.innerHTML = x1 },
      cL: (x0,x1) => { x0.height = x1 },
      cM: x0 => x0.height,
      cN: (x0,x1) => x0.getContext(x1),
      cO: x0 => x0.name,
      d: (x0,x1) => x0.didCreateEngineInitializer(x1),
      dB: o => o.buffer,
      dC: (o, c) => o instanceof c,
      dD: (s) => +s,
      dE: x0 => x0.ctrlKey,
      dF: x0 => x0.isConnected,
      dG: (x0,x1) => { x0.onupgradeneeded = x1 },
      dH: (x0,x1) => x0.fetch(x1),
      dI: (x0,x1) => { x0.method = x1 },
      dJ: x0 => x0.statusText,
      dK: x0 => x0.currentTime,
      dL: (x0,x1) => { x0.width = x1 },
      dM: x0 => x0.width,
      dN: (x0,x1) => { x0.height = x1 },
      dO: x0 => x0.type,
      e: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      eB: Function.prototype.call.bind(DataView.prototype.getUint8),
      eC: (x0,x1) => x0[x1],
      eD: s => {
        if (!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(s)) {
          return NaN;
        }
        return parseFloat(s);
      },
      eE: x0 => x0.getBoundingClientRect(),
      eF: x0 => x0.head,
      eG: x0 => x0.indexedDB,
      eH: x0 => x0.fontFallbackBaseUrl,
      eI: (x0,x1) => { x0.noValidate = x1 },
      eJ: x0 => x0.getAllResponseHeaders(),
      eK: (o, p, v) => o[p] = v,
      eL: x0 => x0.style,
      eM: x0 => new Blob(x0),
      eN: (x0,x1) => { x0.width = x1 },
      eO: (x0,x1) => x0.item(x1),
      f: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      fB: (b, o) => new DataView(b, o),
      fC: x0 => x0.length,
      fD: s => s.trim(),
      fE: x0 => x0.y,
      fF: (x0,x1) => { x0.content = x1 },
      fG: x0 => x0.self,
      fH: (handle) => clearInterval(handle),
      fI: x0 => x0.click(),
      fJ: x0 => x0.status,
      fK: (x0,x1) => { x0.border = x1 },
      fL: x0 => x0.sheet,
      fM: x0 => ({type: x0}),
      fN: (x0,x1) => x0.transferFromImageBitmap(x1),
      fO: x0 => x0.length,
      g: (x0,x1) => ({initializeEngine: x0,autoStart: x1}),
      gB: (b, o, l) => new DataView(b, o, l),
      gC: (string, token) => string.split(token),
      gD: x0 => x0.classList,
      gE: x0 => x0.x,
      gF: (x0,x1) => { x0.name = x1 },
      gG: () => globalThis.window,
      gH: (ms, c) =>
      setInterval(() => dartInstance.exports.$invokeCallback(c), ms),
      gI: (x0,x1) => x0.getElementsByClassName(x1),
      gJ: x0 => x0.response,
      gK: (x0,x1) => { x0.height = x1 },
      gL: x0 => x0.head,
      gM: (x0,x1) => new Blob(x0,x1),
      gN: x0 => x0.rasterEndMilliseconds,
      gO: x0 => x0.files,
      h: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      hB: Function.prototype.call.bind(DataView.prototype.getFloat64),
      hC: o => o instanceof Array,
      hD: x0 => x0.relatedTarget,
      hE: x0 => x0.top,
      hF: (x0,x1) => x0.removeChild(x1),
      hG: (x0,x1) => x0.getRandomValues(x1),
      hH: () => Date.now(),
      hI: (x0,x1) => x0.dispatchEvent(x1),
      hJ: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      hK: (x0,x1) => { x0.width = x1 },
      hL: () => globalThis.document,
      hM: (x0,x1) => x0.appendChild(x1),
      hN: x0 => x0.rasterStartMilliseconds,
      hO: (x0,x1) => { x0.multiple = x1 },
      i: x0 => new Promise(x0),
      iB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      iC: (a, i) => a[i],
      iD: x0 => x0.hasFocus(),
      iE: x0 => x0.left,
      iF: x0 => x0.firstChild,
      iG: () => globalThis.crypto,
      iH: (x0,x1,x2,x3) => x0.pushState(x1,x2,x3),
      iI: (x0,x1) => x0.createEvent(x1),
      iJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      iK: x0 => x0.style,
      iL: x0 => x0.exitFullscreen(),
      iM: x0 => globalThis.URL.revokeObjectURL(x0),
      iN: x0 => x0.imageBitmaps,
      iO: (x0,x1) => { x0.accept = x1 },
      j: (x0,x1,x2) => x0.call(x1,x2),
      jB: Function.prototype.call.bind(DataView.prototype.setFloat64),
      jC: a => a.length,
      jD: x0 => x0.shiftKey,
      jE: x0 => x0.scrollTop,
      jF: x0 => x0.viewConstraints,
      jG: l => new DataView(new ArrayBuffer(l)),
      jH: x0 => x0.history,
      jI: (x0,x1,x2,x3) => x0.initEvent(x1,x2,x3),
      jJ: (x0,x1,x2,x3) => x0.removeEventListener(x1,x2,x3),
      jK: (x0,x1) => { x0.muted = x1 },
      jL: x0 => x0.requestFullscreen(),
      jM: x0 => x0.click(),
      jN: x0 => x0.canvasKitMaximumSurfaces,
      jO: (x0,x1) => { x0.type = x1 },
      k: (constructor, args) => {
        const factoryFunction = constructor.bind.apply(
            constructor, [null, ...args]);
        return new factoryFunction();
      },
      kB: (t, s) => t.set(s),
      kC: (x0,x1) => x0.test(x1),
      kD: x0 => x0.body,
      kE: x0 => x0.offsetTop,
      kF: x0 => x0.hostElement,
      kG: () => typeof dartUseDateNowForTicks !== "undefined",
      kH: x0 => x0.search,
      kI: x0 => x0.readText(),
      kJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      kK: (x0,x1) => { x0.controls = x1 },
      kL: x0 => x0.documentElement,
      kM: x0 => x0.body,
      kN: x0 => x0.nextSibling,
      kO: (x0,x1) => x0.querySelector(x1),
      l: x0 => new Array(x0),
      lB: Function.prototype.call.bind(DataView.prototype.setFloat32),
      lC: x0 => x0.userAgent,
      lD: x0 => x0.visibilityState,
      lE: x0 => x0.scrollLeft,
      lF: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      lG: () => Date.now(),
      lH: x0 => x0.location,
      lI: x0 => x0.clipboard,
      lJ: x0 => x0.withCredentials,
      lK: (x0,x1) => { x0.playbackRate = x1 },
      lL: x0 => x0.paused,
      lM: (x0,x1) => { x0.download = x1 },
      lN: (x0,x1) => x0.debug(x1),
      lO: (x0,x1) => ({src: x0,sizes: x1}),
      m: o => [o],
      mB: Function.prototype.call.bind(DataView.prototype.getFloat32),
      mC: x0 => x0.navigator,
      mD: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      mE: x0 => x0.offsetLeft,
      mF: x0 => ({runApp: x0}),
      mG: () => 1000 * performance.now(),
      mH: x0 => x0.pathname,
      mI: (x0,x1) => x0.writeText(x1),
      mJ: (x0,x1) => { x0.timeout = x1 },
      mK: (x0,x1) => { x0.volume = x1 },
      mL: x0 => x0.naturalHeight,
      mM: (x0,x1) => { x0.href = x1 },
      mN: x0 => x0.hostElement,
      mO: (x0,x1,x2,x3) => ({title: x0,artist: x1,album: x2,artwork: x3}),
      n: (o0, o1) => [o0, o1],
      nB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      nC: Function.prototype.call.bind(String.prototype.toLowerCase),
      nD: x0 => x0.disconnect(),
      nE: x0 => x0.offsetParent,
      nF: (x0,x1) => x0.open(x1),
      nG: (x0,x1) => x0.requestAnimationFrame(x1),
      nH: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      nI: x0 => x0.unlock(),
      nJ: (x0,x1,x2) => x0.setRequestHeader(x1,x2),
      nK: x0 => x0.muted,
      nL: x0 => x0.naturalWidth,
      nM: x0 => globalThis.URL.createObjectURL(x0),
      nN: x0 => x0.location,
      nO: x0 => new MediaMetadata(x0),
      o: (o0, o1, o2) => [o0, o1, o2],
      oB: Function.prototype.call.bind(DataView.prototype.getUint32),
      oC: Object.is,
      oD: x0 => new Intl.Locale(x0),
      oE: x0 => x0.offsetY,
      oF: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      oG: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      oH: x0 => x0.state,
      oI: (x0,x1) => x0.lock(x1),
      oJ: (x0,x1) => { x0.withCredentials = x1 },
      oK: x0 => x0.load(),
      oL: (x0,x1) => { x0.pointerEvents = x1 },
      oM: (o, p) => p in o,
      oN: (x0,x1) => x0.getModifierState(x1),
      oO: (x0,x1) => { x0.metadata = x1 },
      p: (o0, o1, o2, o3) => [o0, o1, o2, o3],
      pB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      pC: x0 => x0.vendor,
      pD: x0 => x0.region,
      pE: x0 => x0.offsetX,
      pF: (x0,x1) => x0.contains(x1),
      pG: x0 => x0.now(),
      pH: x0 => x0.hash,
      pI: x0 => x0.orientation,
      pJ: (x0,x1) => { x0.responseType = x1 },
      pK: x0 => x0.text,
      pL: (x0,x1) => { x0.src = x1 },
      pM: x0 => x0.groups,
      pN: x0 => x0.metaKey,
      pO: x0 => x0.mediaSession,
      q: (x0,x1,x2) => { x0[x1] = x2 },
      qB: Function.prototype.call.bind(DataView.prototype.getInt32),
      qC: (x0,x1) => x0.createTextNode(x1),
      qD: x0 => x0.script,
      qE: (o, p, r) => o.replace(p, () => r),
      qF: x0 => x0.close(),
      qG: x0 => x0.performance,
      qH: x0 => x0.state,
      qI: (x0,x1) => x0.querySelector(x1),
      qJ: (x0,x1,x2) => x0.setItem(x1,x2),
      qK: (x0,x1) => x0[x1],
      qL: x0 => x0.src,
      qM: (x0,x1) => x0.deleteDatabase(x1),
      qN: x0 => x0.altKey,
      qO: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      r: (o, p) => o[p],
      rB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      rC: (x0,x1) => { x0.id = x1 },
      rD: x0 => x0.language,
      rE: (o, p, r) => o.replaceAll(p, () => r),
      rF: (x0,x1,x2) => x0.open(x1,x2),
      rG: x0 => new Uint8Array(x0),
      rH: (x0,x1) => x0.go(x1),
      rI: (x0,x1) => { x0.title = x1 },
      rJ: x0 => x0.localStorage,
      rK: x0 => x0.length,
      rL: x0 => x0.close(),
      rM: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      rN: x0 => x0.ctrlKey,
      rO: (x0,x1,x2) => x0.setActionHandler(x1,x2),
      s: () => globalThis,
      sB: o => o instanceof Uint16Array,
      sC: (x0,x1) => { x0.nonce = x1 },
      sD: x0 => x0.languages,
      sE: x0 => x0.deltaMode,
      sF: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      sG: (x0,x1,x2) => x0.slice(x1,x2),
      sH: (x0,x1) => x0.querySelectorAll(x1),
      sI: (x0,x1) => x0.vibrate(x1),
      sJ: o => o.byteLength,
      sK: x0 => x0.activeCues,
      sL: x0 => x0.height,
      sM: (x0,x1) => x0.deleteObjectStore(x1),
      sN: x0 => x0.isComposing,
      sO: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      t: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      tB: Function.prototype.call.bind(DataView.prototype.getUint16),
      tC: x0 => x0.nonce,
      tD: (x0,x1) => x0.observe(x1),
      tE: x0 => x0.deltaY,
      tF: (x0,x1) => x0.get(x1),
      tG: (x0,x1) => x0.decode(x1),
      tH: (d, digits) => d.toFixed(digits),
      tI: x0 => x0.content,
      tJ: (x0,x1,x2) => x0.register(x1,x2),
      tK: (x0,x1) => { x0.mode = x1 },
      tL: x0 => x0.width,
      tM: x0 => x0.length,
      tN: x0 => x0.code,
      tO: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      u: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      uB: o => o instanceof Int16Array,
      uC: () => globalThis.window.flutterConfiguration,
      uD: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      uE: x0 => x0.deltaX,
      uF: o => {
        const proto = Object.getPrototypeOf(o);
        return proto === Object.prototype || proto === null;
      },
      uG: (x0,x1) => x0.adoptText(x1),
      uH: x0 => x0.maxHeight,
      uI: x0 => x0.document,
      uJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      uK: x0 => x0.track,
      uL: (x0,x1,x2,x3,x4,x5) => x0.createImageBitmap(x1,x2,x3,x4,x5),
      uM: x0 => x0.name,
      uN: x0 => x0.repeat,
      uO: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      v: (x0,x1) => ({addView: x0,removeView: x1}),
      vB: Function.prototype.call.bind(DataView.prototype.getInt16),
      vC: (x0,x1) => x0.attachShadow(x1),
      vD: x0 => new ResizeObserver(x0),
      vE: x0 => x0.wheelDeltaY,
      vF: o => Object.keys(o),
      vG: x0 => x0.first(),
      vH: x0 => x0.maxWidth,
      vI: () => {
        return typeof process != "undefined" &&
               Object.prototype.toString.call(process) == "[object process]" &&
               process.platform == "win32"
      },
      vJ: x0 => new FinalizationRegistry(x0),
      vK: (x0,x1) => { x0.srclang = x1 },
      vL: (x0,x1,x2) => x0.createImageBitmap(x1,x2),
      vM: () => new FileReader(),
      vN: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      vO: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      w: (l, r) => l === r,
      wB: o => o instanceof Uint8ClampedArray,
      wC: (x0,x1) => x0.createElement(x1),
      wD: (x0,x1) => x0.getPropertyValue(x1),
      wE: x0 => x0.wheelDeltaX,
      wF: (o, offsetInBytes, lengthInBytes) => {
        var dst = new ArrayBuffer(lengthInBytes);
        new Uint8Array(dst).set(new Uint8Array(o, offsetInBytes, lengthInBytes));
        return new DataView(dst);
      },
      wG: x0 => x0.next(),
      wH: x0 => x0.minHeight,
      wI: () => {
        // On browsers return `globalThis.location.href`
        if (globalThis.location != null) {
          return globalThis.location.href;
        }
        return null;
      },
      wJ: () => globalThis.FinalizationRegistry,
      wK: (x0,x1) => { x0.label = x1 },
      wL: (x0,x1) => x0.createImageBitmap(x1),
      wM: (x0,x1) => x0.readAsArrayBuffer(x1),
      wN: x0 => globalThis.Wakelock.toggle(x0),
      wO: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      x: x0 => x0.random(),
      xB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      xC: x0 => x0.scale,
      xD: x0 => globalThis.parseFloat(x0),
      xE: x0 => x0.bottom,
      xF: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      xG: x0 => x0.current(),
      xH: x0 => x0.minWidth,
      xI: () => new AbortController(),
      xJ: x0 => x0.videoHeight,
      xK: (x0,x1) => { x0.kind = x1 },
      xL: x0 => new Blob(x0),
      xM: x0 => x0.result,
      xN: x0 => x0.id,
      xO: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      y: () => globalThis.Math,
      yB: Function.prototype.call.bind(DataView.prototype.setInt32),
      yC: x0 => x0.visualViewport,
      yD: (x0,x1) => x0.getComputedStyle(x1),
      yE: x0 => x0.right,
      yF: (x0,x1,x2) => x0.transaction(x1,x2),
      yG: (x0,x1) => new Intl.v8BreakIterator(x0,x1),
      yH: (x0,x1) => x0.removeProperty(x1),
      yI: (x0,x1,x2,x3,x4,x5) => ({method: x0,headers: x1,body: x2,credentials: x3,redirect: x4,signal: x5}),
      yJ: x0 => x0.videoWidth,
      yK: (x0,x1) => { x0.src = x1 },
      yL: x0 => x0.close(),
      yM: (x0,x1,x2,x3) => x0.open(x1,x2,x3),
      yN: (x0,x1) => { x0.id = x1 },
      yO: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      z: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      zB: Function.prototype.call.bind(DataView.prototype.setUint32),
      zC: x0 => x0.devicePixelRatio,
      zD: x0 => x0.documentElement,
      zE: x0 => x0.clientY,
      zF: (x0,x1) => x0.objectStore(x1),
      zG: x0 => x0.v8BreakIterator,
      zH: (x0,x1) => x0.add(x1),
      zI: (x0,x1) => globalThis.fetch(x0,x1),
      zJ: (x0,x1,x2) => x0.setAttribute(x1,x2),
      zK: (x0,x1) => x0.querySelector(x1),
      zL: x0 => x0.naturalHeight,
      zM: x0 => x0.type,
      zN: (x0,x1) => x0.canShare(x1),
      zO: (x0,x1,x2) => ({duration: x0,playbackRate: x1,position: x2}),

    };

    const baseImports = {
      _: dart2wasm,
      Math: Math,
      Date: Date,
      Object: Object,
      Array: Array,
      Reflect: Reflect,
      WebAssembly: {
        JSTag: WebAssembly.JSTag,
      },
      "": new Proxy({}, { get(_, prop) { return prop; } }),

    };

    

    dartInstance = await WebAssembly.instantiate(this.module, {
      ...baseImports,
      ...additionalImports,
      
    });

    return new InstantiatedApp(this, dartInstance);
  }
}

class InstantiatedApp {
  constructor(compiledApp, instantiatedModule) {
    this.compiledApp = compiledApp;
    this.instantiatedModule = instantiatedModule;
  }

  // Call the main function with the given arguments.
  invokeMain(...args) {
    this.instantiatedModule.exports.$invokeMain(args);
  }
}
