#!/usr/bin/env python3
"""Gemini API（Nano Banana 3）で画像を生成・編集し、保存先のパスを標準出力に表示する。

終了コード:
  0  成功
  1  APIエラー、通信エラー、画像が返らなかった
  2  引数や入力ファイルの誤り（APIは呼んでいない）
  3  APIキーが見つからない（APIは呼んでいない）
  4  APIキー、権限、課金の問題でAPIに拒否された
"""

import argparse
import base64
import binascii
import http.client
import json
import os
import platform
import re
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

API_URL = "https://generativelanguage.googleapis.com/v1beta/interactions"
API_REVISION = "2026-05-20"
MODEL = "gemini-nano-banana-3"
KEYCHAIN_SERVICE = "gemini-api-key"
TIMEOUT_SECONDS = 600

SIZES = ["1K", "2K", "4K", "8K"]
ASPECT_RATIOS = [
    "1:1", "1:4", "1:8", "2:3", "3:2", "3:4", "4:1",
    "4:3", "4:5", "5:4", "8:1", "9:16", "16:9", "21:9",
]
MAX_IMAGES = 14
OUTPUT_TYPES = {".png": "image/png", ".jpg": "image/jpeg", ".jpeg": "image/jpeg"}

EXIT_API = 1
EXIT_INPUT = 2
EXIT_NO_KEY = 3
EXIT_KEY_REJECTED = 4

SETUP_HINT = "このスキルの references/setup.md を読み、今の環境に合う手順を案内してください。"


class Failure(Exception):
    def __init__(self, code, message):
        super().__init__(message)
        self.code = code


class NoRedirect(urllib.request.HTTPRedirectHandler):
    """リダイレクト先のホストへAPIキーのヘッダーを送らないよう、追跡しない。"""

    def redirect_request(self, *args, **kwargs):
        return None


def in_cloud():
    return os.environ.get("CLAUDE_CODE_REMOTE") == "true"


def find_key():
    """APIキーを返す。Claude Cloudでは、プロキシがヘッダーを付けるので None を返す。"""
    key = os.environ.get("GEMINI_API_KEY", "").strip()
    detail = ""
    if not key and platform.system() == "Darwin":
        try:
            result = subprocess.run(
                ["security", "find-generic-password", "-s", KEYCHAIN_SERVICE, "-w"],
                stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=60,
            )
            if result.returncode == 0:
                key = result.stdout.decode("utf-8", "replace").strip()
            elif result.returncode != 44:  # 44 は項目が存在しないとき
                detail = f"（キーチェーンを読めませんでした。securityの終了コード: {result.returncode}）"
        except (OSError, subprocess.TimeoutExpired):
            detail = "（キーチェーンを読めませんでした）"
    if key:
        # 不正な文字を含むと、http.client の例外メッセージに値がそのまま載る
        if not re.fullmatch(r"[\x21-\x7e]+", key):
            raise Failure(EXIT_KEY_REJECTED, f"APIキーに空白や改行などの不正な文字が含まれています。{SETUP_HINT}")
        return key
    if in_cloud():
        return None
    raise Failure(EXIT_NO_KEY, f"Gemini APIキーが見つかりません{detail}。{SETUP_HINT}")


def image_type(data):
    if data.startswith(b"\x89PNG\r\n\x1a\n"):
        return "image/png"
    if data.startswith(b"\xff\xd8\xff"):
        return "image/jpeg"
    if data[:4] == b"RIFF" and data[8:12] == b"WEBP":
        return "image/webp"
    if data[4:8] == b"ftyp" and data[8:12] in (b"heic", b"heix"):
        return "image/heic"
    return None


def read_image(path):
    try:
        data = Path(path).expanduser().read_bytes()
    except OSError as error:
        raise Failure(EXIT_INPUT, f"参照画像を読めません: {path}（{error.strerror}）")
    mime_type = image_type(data)
    if not mime_type:
        raise Failure(EXIT_INPUT, f"対応していない画像形式です（PNG、JPEG、WebP、HEICのみ）: {path}")
    return {"type": "image", "mime_type": mime_type, "data": base64.b64encode(data).decode("ascii")}


def resolve_output(output, transparent):
    """保存先のパスとMIMEタイプを決める。課金後に保存で失敗しないよう、先に確かめる。"""
    default_name = time.strftime("image-%Y%m%d-%H%M%S.png")
    if not output:
        path = Path.cwd() / default_name
    else:
        path = Path(output).expanduser()
        if output.endswith("/") or path.is_dir():
            path = path / default_name
    mime_type = OUTPUT_TYPES.get(path.suffix.lower())
    if not mime_type:
        raise Failure(EXIT_INPUT, f"保存先の拡張子は .png、.jpg、.jpeg のどれかにしてください: {path}")
    if transparent and mime_type != "image/png":
        raise Failure(EXIT_INPUT, "透過背景を使うときは、保存先の拡張子を .png にしてください。")
    try:
        path.parent.mkdir(parents=True, exist_ok=True)
    except OSError as error:
        raise Failure(EXIT_INPUT, f"保存先のフォルダを作れません: {path.parent}（{error.strerror}）")
    if not os.access(path.parent, os.W_OK):
        raise Failure(EXIT_INPUT, f"保存先のフォルダに書き込めません: {path.parent}")
    return path.resolve(), mime_type


def build_request(prompt, images, size, aspect, transparent, mime_type):
    response_format = {"type": "image", "mime_type": mime_type, "image_size": size}
    if aspect:
        response_format["aspect_ratio"] = aspect
    if transparent:
        response_format["background"] = "transparent"
    return {
        "model": MODEL,
        "input": [{"type": "text", "text": prompt}] + images,
        "response_format": response_format,
        # 指定しないと、指示文と画像がGoogle側に最長55日保存される
        "store": False,
    }


def redact(text, key):
    if key:
        text = text.replace(key, "[APIキー]")
    return re.sub(r"AIza[\w-]{10,}|AQ\.[\w-]{10,}", "[APIキー]", text)


def describe_error(body, key):
    """エラー本文から (code, message) を取り出す。"""
    try:
        parsed = json.loads(body)
        # キーが無効なときなど、ドキュメントと違って配列で包まれて返ることがある
        error = (parsed[0] if isinstance(parsed, list) else parsed)["error"]
        code = str(error.get("status") or error.get("code") or "")
        message = str(error.get("message") or "")
    except (ValueError, LookupError, TypeError, AttributeError):
        code, message = "", body.decode("utf-8", "replace")
    return redact(code, key), redact(" ".join(message.split()), key)[:500]


def http_failure(status, body, key):
    code, message = describe_error(body, key)
    text = f"Gemini APIがエラーを返しました: HTTP {status} {code} {message}".rstrip()
    # 課金が未設定だと、無料枠の上限0として429が返る。通常の回数制限と違い、待っても直らない
    no_billing = (
        status == 429
        and re.search(r"limit: 0(?![\d.])", message)
        and re.search(r"free[ _]tier", message, re.IGNORECASE)
    )
    rejected = (
        status in (401, 402, 403)
        or no_billing
        or code.lower() == "failed_precondition"
        or b"API_KEY_INVALID" in body
    )
    if not rejected:
        return Failure(EXIT_API, text)
    if key is None:
        text += "\nClaude CloudのNetwork secretsにキーが未登録か、登録したキーに問題があります。"
    else:
        text += "\nAPIキー、権限、課金のどれかに問題があります。"
    return Failure(EXIT_KEY_REJECTED, text + SETUP_HINT)


def call_api(payload, key):
    headers = {"Content-Type": "application/json", "Api-Revision": API_REVISION}
    if key:
        headers["x-goog-api-key"] = key
    request = urllib.request.Request(
        API_URL, data=json.dumps(payload).encode("utf-8"), headers=headers, method="POST"
    )
    try:
        with urllib.request.build_opener(NoRedirect).open(request, timeout=TIMEOUT_SECONDS) as response:
            body = response.read()
    except urllib.error.HTTPError as error:
        raise http_failure(error.code, error.read(), key)
    except (OSError, http.client.HTTPException) as error:
        reason = redact(str(getattr(error, "reason", error)), key)
        raise Failure(EXIT_API, f"Gemini APIと通信できませんでした: {reason}")
    try:
        result = json.loads(body)
    except ValueError:
        result = None
    if not isinstance(result, dict):
        raise Failure(EXIT_API, "Gemini APIの応答を解釈できませんでした。")
    if result.get("error"):
        code, message = describe_error(body, key)
        raise Failure(EXIT_API, f"画像を生成できませんでした: {code} {message}".rstrip())
    return result


def extract_images(result, key):
    images, texts = [], []
    for step in result.get("steps") or []:
        # thought の画像は途中経過なので使わない
        if step.get("type") != "model_output":
            continue
        for block in step.get("content") or []:
            if block.get("type") == "image" and block.get("data"):
                try:
                    images.append(base64.b64decode(block["data"], validate=True))
                except binascii.Error:
                    raise Failure(EXIT_API, "Gemini APIが返した画像データが壊れています。")
            elif block.get("type") == "text":
                texts.append(block.get("text") or "")
    if not images:
        text = redact(" ".join(" ".join(texts).split()), key)[:500]
        raise Failure(EXIT_API, f"画像が返りませんでした: status={result.get('status')} {text}".rstrip())
    return images


def save(data, path):
    """既存のファイルは上書きせず、空いている連番を付けて保存する。"""
    actual = image_type(data)
    if actual and actual != OUTPUT_TYPES[path.suffix.lower()]:
        path = path.with_suffix("." + actual.split("/")[1].replace("jpeg", "jpg"))
    candidate, number = path, 2
    while True:
        try:
            with open(candidate, "xb") as file:
                file.write(data)
            return candidate
        except FileExistsError:
            candidate = path.with_name(f"{path.stem}-{number}{path.suffix}")
            number += 1


def parse_args():
    parser = argparse.ArgumentParser(description="Gemini API（Nano Banana 3）で画像を生成・編集する")
    parser.add_argument("prompt", help="指示文。- なら標準入力から読む")
    parser.add_argument("-i", "--image", action="append", default=[], metavar="PATH",
                        help=f"参照画像。複数回指定できる（最大{MAX_IMAGES}枚）")
    parser.add_argument("-s", "--size", choices=SIZES, default="1K", help="画像サイズ（標準: 1K）")
    parser.add_argument("-a", "--aspect", choices=ASPECT_RATIOS, metavar="RATIO",
                        help="縦横比。省略すると参照画像に合わせ、なければ1:1。選択肢: " + " ".join(ASPECT_RATIOS))
    parser.add_argument("-t", "--transparent", action="store_true", help="背景を透過にする（PNGのみ）")
    parser.add_argument("-o", "--output", metavar="PATH",
                        help="保存先のファイル（.png / .jpg）かフォルダ。標準は作業中のフォルダ")
    return parser.parse_args()


def run():
    args = parse_args()
    prompt = (sys.stdin.read() if args.prompt == "-" else args.prompt).strip()
    if not prompt:
        raise Failure(EXIT_INPUT, "指示文が空です。")
    if len(args.image) > MAX_IMAGES:
        raise Failure(EXIT_INPUT, f"参照画像は{MAX_IMAGES}枚までです。")
    key = find_key()
    images = [read_image(path) for path in args.image]
    path, mime_type = resolve_output(args.output, args.transparent)
    payload = build_request(prompt, images, args.size, args.aspect, args.transparent, mime_type)
    for data in extract_images(call_api(payload, key), key):
        try:
            print(save(data, path))
        except OSError as error:
            raise Failure(EXIT_API, f"画像を保存できませんでした: {path}（{error.strerror}）")


def main():
    try:
        run()
    except Failure as failure:
        print(f"error: {failure}", file=sys.stderr)
        return failure.code
    return 0


if __name__ == "__main__":
    sys.exit(main())
