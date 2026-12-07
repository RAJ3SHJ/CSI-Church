import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

/// Grabs a frame from the video (about 1 second in) as a JPEG, using the browser.
/// Returns null if anything goes wrong; the caller then falls back to a plain play tile.
Future<Uint8List?> videoThumbnail(Uint8List bytes, String mime) async {
  String? url;
  try {
    final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mime));
    url = web.URL.createObjectURL(blob);
    final v = web.document.createElement('video') as web.HTMLVideoElement;
    v.muted = true;
    v.preload = 'auto';
    v.setAttribute('playsinline', '');
    v.src = url;
    await web.EventStreamProviders.loadedDataEvent.forTarget(v).first.timeout(const Duration(seconds: 15));
    final d = v.duration;
    final seekTo = (d.isNaN || d.isInfinite) ? 0.0 : (d > 2 ? 1.0 : d / 2);
    final seeked = web.EventStreamProviders.seekedEvent.forTarget(v).first.timeout(const Duration(seconds: 10));
    v.currentTime = seekTo;
    await seeked;
    final vw = v.videoWidth, vh = v.videoHeight;
    if (vw == 0 || vh == 0) return null;
    final w = vw > 640 ? 640 : vw;
    final h = (vh * w / vw).round();
    final canvas = web.document.createElement('canvas') as web.HTMLCanvasElement;
    canvas.width = w;
    canvas.height = h;
    final ctx = canvas.getContext('2d') as web.CanvasRenderingContext2D;
    ctx.drawImage(v, 0, 0, w.toDouble(), h.toDouble());
    final out = Completer<Uint8List?>();
    canvas.toBlob((web.Blob? b) {
      if (b == null) {
        out.complete(null);
        return;
      }
      b.arrayBuffer().toDart.then((buf) => out.complete(buf.toDart.asUint8List()),
          onError: (_) => out.complete(null));
    }.toJS, 'image/jpeg', 0.8.toJS);
    return await out.future.timeout(const Duration(seconds: 10));
  } catch (_) {
    return null;
  } finally {
    if (url != null) web.URL.revokeObjectURL(url);
  }
}
