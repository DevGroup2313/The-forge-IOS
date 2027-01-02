import Foundation
import WebKit

/* serves the bundled www folder at the app scheme (carpe-app, kept for
   every app made by The Forge: it names where the app stores your work) */
final class ShellSchemeHandler: NSObject, WKURLSchemeHandler {

    func webView(_ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask) {
        guard let url = urlSchemeTask.request.url else {
            urlSchemeTask.didFailWithError(URLError(.badURL))
            return
        }
        // 679: the whole path under www, not its last name alone (The Offline Project keeps its rooms in folders of its own);
        // a path that climbs out of www is refused
        let parts = url.path.split(separator: "/").map(String.init).filter { !$0.isEmpty }
        if parts.contains("..") || parts.contains(".") {
            urlSchemeTask.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        let last = parts.last ?? "the_forge.html"
        let base = (last as NSString).deletingPathExtension
        let ext  = (last as NSString).pathExtension
        let dir  = (["www"] + parts.dropLast()).joined(separator: "/")
        // first the whole path; else the last name in www itself, as before 679 (the apps The Forge carries sit flat in www,
        // beside the quick page, which asks for them under the_forge_parts/)
        guard let fileURL = Bundle.main.url(forResource: base, withExtension: ext, subdirectory: dir)
                         ?? Bundle.main.url(forResource: base, withExtension: ext, subdirectory: "www"),
              let data = try? Data(contentsOf: fileURL) else {
            urlSchemeTask.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        let response = URLResponse(url: url,
                                   mimeType: Self.mimeType(for: ext),
                                   expectedContentLength: data.count,
                                   textEncodingName: "utf-8")
        urlSchemeTask.didReceive(response)
        urlSchemeTask.didReceive(data)
        urlSchemeTask.didFinish()
    }

    func webView(_ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask) {}

    private static func mimeType(for ext: String) -> String {
        switch ext.lowercased() {
        case "html", "htm": return "text/html"
        case "css":         return "text/css"
        case "js":          return "text/javascript"
        case "json", "webmanifest": return "application/json"
        case "png":         return "image/png"
        case "svg":         return "image/svg+xml"
        case "ico":         return "image/x-icon"
        case "webp":        return "image/webp"
        case "jpg", "jpeg": return "image/jpeg"
        case "gif":         return "image/gif"
        case "woff2":       return "font/woff2"
        case "woff":        return "font/woff"
        case "ttf":         return "font/ttf"
        case "otf":         return "font/otf"
        case "mp3":         return "audio/mpeg"
        case "mp4":         return "video/mp4"
        case "webm":        return "video/webm"
        case "wasm":        return "application/wasm"
        case "txt":         return "text/plain"
        default:            return "application/octet-stream"
        }
    }
}
