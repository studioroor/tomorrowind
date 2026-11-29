#!/usr/bin/env python3
"""Cuts the OpenTW film from the frames filmed by tools/film_opentw.sh.

    tools/film_opentw.sh .playtest/otf
    tools/make_opentw_film.py .playtest/otf [out.mp4] [--music file.wav]

Writes <take>/opentw.mp4 (or out.mp4): the three shots one after another, each
with its caption, in the trailers' look (tools/make_trailer.py). Needs ffmpeg
and Pillow.
"""
import argparse
import os
import re
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_trailer as mt  # noqa: E402  (captions, font, grade)

FPS = 30
# shot name in the scene: (caption, its first seconds on screen without one)
CAPTIONS = {
    'plot': [(0.0, 2.4, 'OpenTW: an OpenMW that can change the land'),
             (2.6, 99, 'Every building gets level, paved ground, even on a slope')],
    'roads': [(0.0, 99, 'and a road to the middle of town')],
    'tool': [(0.0, 7.4, 'Press L to landscape: raise and lower the ground'),
             (7.6, 11.4, 'and paint it: paths, sand, fields'),
             (11.6, 99, 'An optional engine: saves still load on stock OpenMW')],
}


def shots_from_log(path):
    """[(name, first frame, last frame)] from the scene's log (frames 1-based)."""
    starts, last = [], None
    for line in open(path, errors='replace'):
        # OpenMW logs a print's values separated by tabs
        m = re.search(r'\[OPENTW_FILM\]\s+shot\s+(\w+)\s+from frame\s+(\d+)', line)
        if m:
            starts.append((m[1], int(m[2])))
        m = re.search(r'\[OPENTW_FILM\]\s+done, frames\s+(\d+)', line)
        if m:
            last = int(m[1])
    if not starts or last is None:
        sys.exit('no finished film in ' + path)
    return [(name, a, (starts[i + 1][1] - 1 if i + 1 < len(starts) else last)) for i, (name, a) in enumerate(starts)]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('take')
    ap.add_argument('out', nargs='?')
    ap.add_argument('--music', help='a WAV to play under it (faded in and out)')
    args = ap.parse_args()
    take = os.path.abspath(args.take)
    out = os.path.abspath(args.out or os.path.join(take, 'opentw.mp4'))
    frames_dir = os.path.join(take, 'userdata/screenshots')
    names = sorted(os.listdir(frames_dir), key=lambda x: int(re.findall(r'\d+', x)[-1]))
    shots = shots_from_log(os.path.join(take, 'stdout.log'))
    from PIL import Image
    size = Image.open(os.path.join(frames_dir, names[0])).size
    tmp = tempfile.mkdtemp(prefix='opentw-film-')
    # The engine saves a few frames fewer than the scene asks for (two shots
    # close together can get the same file name), and the files are numbered
    # without gaps, so the loss is spread evenly over the film.
    total = shots[-1][2]
    def frame_file(k):  # k: 1-based frame as the scene counts it
        return names[min(len(names) - 1, (k - 1) * len(names) // total)]
    clips = []
    for i, (name, a, b) in enumerate(shots):
        listing = os.path.join(tmp, '%s.txt' % name)
        with open(listing, 'w') as f:
            for k in range(a, b + 1):
                f.write("file '%s'\nduration %f\n" % (os.path.join(frames_dir, frame_file(k)), 1 / FPS))
        dur = (b - a + 1) / FPS
        cmd = ['ffmpeg', '-y', '-hide_banner', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', listing]
        chain = '[0:v]fps=%d,%s,format=rgba[v0]' % (FPS, mt.BASE)
        for j, (t0, t1, text) in enumerate(CAPTIONS.get(name, [])):
            png = os.path.join(tmp, '%s-%d.png' % (name, j))
            mt.card('caption', text, size, png)
            cmd += ['-loop', '1', '-i', png]
            t1 = min(t1, dur - 0.3)
            chain += (';[%d:v]format=rgba,fade=in:st=%.2f:d=0.35:alpha=1,fade=out:st=%.2f:d=0.35:alpha=1[c%d]'
                      ';[v%d][c%d]overlay=shortest=1[v%d]') % (j + 1, t0, t1 - 0.35, j, j, j, j + 1)
            last = j + 1
        n = len(CAPTIONS.get(name, []))
        fades = 'fade=in:st=0:d=0.5,' if i == 0 else ''
        fades += 'fade=out:st=%.2f:d=0.8,' % (dur - 0.8) if i == len(shots) - 1 else ''
        chain += ';[v%d]%sformat=yuv420p[out]' % (n, fades)
        clip = os.path.join(tmp, '%02d-%s.mp4' % (i, name))
        cmd += ['-filter_complex', chain, '-map', '[out]', '-t', '%.3f' % dur, '-r', str(FPS),
                '-c:v', 'libx264', '-crf', '17', '-preset', 'slow', clip]
        mt.run(cmd)
        clips.append(clip)
        print('%s: frames %d-%d, %.1f s' % (name, a, b, dur))
    joined = os.path.join(tmp, 'joined.txt')
    with open(joined, 'w') as f:
        f.writelines("file '%s'\n" % c for c in clips)
    silent = out if not args.music else os.path.join(tmp, 'silent.mp4')
    mt.run(['ffmpeg', '-y', '-hide_banner', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', joined,
            '-c', 'copy', '-movflags', '+faststart', silent])
    if args.music:
        total = float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', silent],
                                     capture_output=True, text=True).stdout)
        mt.run(['ffmpeg', '-y', '-hide_banner', '-loglevel', 'error', '-i', silent, '-i', os.path.abspath(args.music),
                '-filter_complex', '[1:a]afade=in:st=0:d=1.5,afade=out:st=%.2f:d=2.5[a]' % (total - 2.5),
                '-map', '0:v', '-map', '[a]', '-t', '%.3f' % total, '-c:v', 'copy', '-c:a', 'aac', '-b:a', '256k',
                '-movflags', '+faststart', out])
    print(out)


if __name__ == '__main__':
    main()
