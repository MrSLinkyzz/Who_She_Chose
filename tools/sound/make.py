"""Makes the game's sounds and writes them into sounds/. They are original. Run: python3 make.py"""
import math, os, struct, wave

RATE = 44100
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../sounds')


def blank(seconds):
    return [0.0] * int(RATE * seconds)


def bell(out, start, freq, loud, fade, tones=((1, 1), (2, .28), (3.98, .16))):
    """A soft struck note. fade is how long it takes to die away, in seconds."""
    first = int(start * RATE)
    for i in range(first, len(out)):
        t = (i - first) / RATE
        rise = min(1, t / .004)
        for k, amount in tones:
            out[i] += loud * rise * amount * math.exp(-t * (3 + k) / fade) * math.sin(2 * math.pi * freq * k * t)


def pop(out, start, low, high, loud, long):
    """A round blip that slides upward."""
    first = int(start * RATE)
    turn = 0
    for i in range(first, min(len(out), first + int(long * RATE))):
        t = (i - first) / RATE / long
        turn += 2 * math.pi * (low + (high - low) * t ** .6) / RATE
        out[i] += loud * min(1, t / .06) * (1 - t) ** 1.8 * (math.sin(turn) + .15 * math.sin(2 * turn))


def save(name, out, peak):
    top = max(abs(v) for v in out)
    tail = int(.02 * RATE)
    data = [v / top * peak * min(1, (len(out) - i) / tail) for i, v in enumerate(out)]
    path = os.path.join(ROOT, name, name + '.wav')
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b''.join(struct.pack('<h', round(v * 32767)) for v in data))
    print(name, round(len(out) / RATE, 2), 's')


# The phone wants you: three rising notes, clear but not sharp
alert = blank(.95)
for at, note in ((0, 880), (.11, 1108.7), (.22, 1318.5)):
    bell(alert, at, note, .8 if at < .2 else 1, 1.0)
save('snd_phone_alert', alert, .55)

# A message lands in the chat you are looking at: one small, quiet pop
message = blank(.2)
pop(message, 0, 420, 880, 1, .13)
save('snd_message', message, .4)
