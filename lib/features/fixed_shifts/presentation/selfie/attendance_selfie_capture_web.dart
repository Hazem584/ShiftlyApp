import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/location/captured_selfie.dart';
import 'package:shiftly/core/location/selfie_capture.dart';

@JS('eval')
external JSAny? _jsEval(JSString script);

const _frontCameraOverlayTemplate = r'''
(() => new Promise(async (resolve) => {
  let stream;
  let closed = false;
  const host = document.createElement('div');
  host.style.cssText = 'position:fixed;inset:0;z-index:999999;background:rgba(10,14,26,0.94);display:flex;flex-direction:column;align-items:center;justify-content:center;padding:16px;color:#fff;font-family:Cairo,sans-serif;text-align:center;';
  host.innerHTML = `
    <div dir="__DIR__" role="dialog" aria-modal="true" aria-label="__TITLE__" style="max-width:420px;width:100%;max-height:100%;overflow:auto;box-sizing:border-box;background:#161c2e;border-radius:20px;padding:18px;box-shadow:0 16px 40px rgba(0,0,0,0.5);">
      <div style="font-size:17px;font-weight:700;margin-bottom:6px;">__TITLE__</div>
      <div style="position:relative;width:100%;aspect-ratio:1/1;background:#000;border-radius:16px;overflow:hidden;margin-bottom:14px;">
        <video id="shiftly-selfie-video" autoplay playsinline muted style="width:100%;height:100%;object-fit:cover;transform:scaleX(-1);"></video>
        <div style="position:absolute;inset:14% 20%;border:2.5px dashed #6ee7b7;border-radius:50%;pointer-events:none;box-shadow:0 0 0 999px rgba(0,0,0,0.32);"></div>
      </div>
      <div style="font-size:13px;color:#cbd5e1;line-height:1.5;margin-bottom:12px;">
        __INSTRUCTIONS__
      </div>
      <div style="display:flex;gap:10px;justify-content:center;">
        <button id="shiftly-selfie-cancel" type="button" style="flex:1;padding:12px;border-radius:12px;border:1px solid #475569;background:transparent;color:#fff;font-family:inherit;font-size:14px;cursor:pointer;">__CANCEL__</button>
        <button id="shiftly-selfie-snap" type="button" disabled style="flex:2;padding:12px;border-radius:12px;border:none;background:#6ee7b7;color:#0f172a;font-family:inherit;font-weight:700;font-size:14px;cursor:pointer;">__BUTTON__</button>
      </div>
    </div>`;
  document.body.appendChild(host);
  const cleanup = (val) => {
    if (closed) return;
    closed = true;
    if (stream) stream.getTracks().forEach((t) => t.stop());
    host.remove();
    resolve(val);
  };
  host.querySelector('#shiftly-selfie-cancel').onclick = () => cleanup('');
  try {
    const devices = navigator.mediaDevices;
    if (!devices?.getUserMedia) throw new Error();
    try {
      stream = await devices.getUserMedia({ video: { facingMode: { ideal: 'user' }, width: { ideal: 640 }, height: { ideal: 640 } }, audio: false });
    } catch (_) { stream = await devices.getUserMedia({ video: true, audio: false }); }
    if (closed) {
      stream.getTracks().forEach((track) => track.stop());
      return;
    }
    const video = host.querySelector('#shiftly-selfie-video');
    video.srcObject = stream;
    await video.play();
    if (closed) return;
    const snap = host.querySelector('#shiftly-selfie-snap');
    snap.disabled = false;
    snap.onclick = () => {
      if (!video.videoWidth || !video.videoHeight) return;
      const c = document.createElement('canvas');
      c.width = 480; c.height = 480;
      const ctx = c.getContext('2d');
      ctx.translate(480, 0); ctx.scale(-1, 1);
      const side = Math.min(video.videoWidth, video.videoHeight);
      ctx.drawImage(video, (video.videoWidth - side) / 2, (video.videoHeight - side) / 2,
        side, side, 0, 0, 480, 480);
      const dataUrl = c.toDataURL('image/jpeg', 0.72);
      cleanup(dataUrl.split(',')[1] || '');
    };
  } catch (_) {
    cleanup('__ERROR__');
  }
}))()
''';

final _frontCameraOverlayScript = _frontCameraOverlayTemplate
    .replaceAll('__TITLE__', attendanceSelfieTitle)
    .replaceFirst(
      '__INSTRUCTIONS__',
      attendanceSelfieInstructions.replaceAll('\n', '<br/>'),
    )
    .replaceFirst('__BUTTON__', attendanceSelfieButtonLabel);

Future<CapturedSelfie?> showFrontCamera(BuildContext context) async {
  final isAr = Localizations.maybeLocaleOf(context)?.languageCode == 'ar';
  final script = _frontCameraOverlayScript
      .replaceFirst('__DIR__', isAr ? 'rtl' : 'ltr')
      .replaceFirst('__CANCEL__', isAr ? 'إلغاء' : 'Cancel');
  try {
    final promise = _jsEval(script.toJS) as JSPromise<JSString?>;
    final result = (await promise.toDart)?.toDart ?? '';
    if (result != '__ERROR__') {
      return result.isEmpty ? null : CapturedSelfie(base64: result);
    }
  } catch (_) {}
  throw const ApiException(
    code: 'SELFIE_CAMERA_UNAVAILABLE',
    message: 'Allow camera access and take a front-camera selfie to clock in.',
    kind: FailureKind.validation,
  );
}
