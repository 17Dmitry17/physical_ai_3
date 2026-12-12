"""Визуализация демо-эпизода (Урок 3).

Запуск:
    python3 visualize_episode.py
"""
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

EPISODE_PATH = "dataset/demo/episode_0000.npz"
FRAMES = [0, 10, 20, 30]
OUT_PATH = "episode_frames.png"


def main():
    data = np.load(EPISODE_PATH)
    obs = data["obs"]
    actions = data["actions"]

    print(f"obs shape:     {obs.shape} dtype={obs.dtype}")
    print(f"actions shape: {actions.shape} dtype={actions.dtype}")
    print(f"success:       {int(data['success'])}")

    fig, axes = plt.subplots(1, len(FRAMES), figsize=(4 * len(FRAMES), 4))
    for ax, t in zip(axes, FRAMES):
        if t >= len(obs):
            ax.set_title(f"t={t} (нет кадра)")
            ax.axis("off")
            continue
        ax.imshow(obs[t])
        ax.set_title(f"t={t}")
        ax.axis("off")
        print(f"action[{t}] = {np.array2string(actions[t], precision=3)}")

    fig.tight_layout()
    fig.savefig(OUT_PATH, dpi=100)
    print(f"Сохранено: {OUT_PATH}")


if __name__ == "__main__":
    main()
