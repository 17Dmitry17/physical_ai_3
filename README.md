# Практика №3 по Physical AI

**Цель** — научить Franka Panda переносить куб в заданную точку по изображению с камеры на захвате и сравнить результат с экспертом в MuJoCo.

В работе разобран демонстрационный эпизод, реализованы запись данных в LeRobot, шаг обучения Behavior Cloning и управление роботом по кадрам с камеры. Модель **bc_1k** обучена на 1 000 демонстрациях. Для сравнения использована **готовая bc_10k из архива курса**.

## Результаты

| Модель | Лучший eval loss | Финальный eval loss | Успехи | SR |
|---|---:|---:|---:|---:|
| bc_1k | 0.0448 | 0.0458 | 34/50 | 68% |
| bc_10k | 0.0181 | 0.0182 | 46/50 | 92% |
| RL expert | — | — | 49/50 | 98% |

Оценка проводилась на CUDA, по 50 эпизодов с начальным seed 999. У bc_10k на 12 успешных переносов больше, чем у bc_1k, и на три меньше, чем у эксперта. Чаще всего BC-модели теряли куб после подъёма.

[Графики обучения](screenshots/loss.png) · [Результаты всех 150 попыток](results/rollout.csv)

## Отчёты

1. [Демонстрационный эпизод](reports/01_demo.md)
2. [Сбор датасетов](reports/02_data.md)
3. [Обучение BC и окружение](reports/03_training.md)
4. [Rollout и ошибки моделей](reports/04_rollout.md)
5. [Итоги, сложности и расхождение CPU с CUDA](reports/05_summary.md)

## Запуск в PowerShell

Нужны Git, Python 3.12 и при клонировании этого репозитория Git LFS. После клонирования выполните `git lfs pull`. В переданном ZIP оба файла весов уже есть.

Из корня этой работы запустите подготовку. Скрипт создаёт папку `course`, берёт эксперта и сцену из [проекта курса](https://git.sourcecraft.dev/practicum/ap-physiclaai-3), копирует изменённые скрипты и проверяет веса. Для доступа к SourceCraft может понадобиться учётная запись курса.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\setup.ps1
```

Если проект курса уже клонирован, вместо команды выше укажите путь к его Git-репозиторию. Используется коммит `ac5cd20`, локальные изменения в исходнике не затрагиваются.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\setup.ps1 -Source ..\ap-physiclaai-3
```

Установка для инференса на CPU и запуск трёх моделей

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install torch==2.14.0 torchvision==0.29.0 --index-url https://download.pytorch.org/whl/cpu
.\.venv\Scripts\python.exe -m pip install mujoco==3.11.0 timm==1.0.28 numpy==2.5.4
Set-Location course
$python = '..\.venv\Scripts\python.exe'
& $python inference.py --model bc --checkpoint logs/bc_1k/checkpoints/best.pt --episodes 50 --seed 999
& $python inference.py --model bc --checkpoint logs/bc_10k/checkpoints/best.pt --episodes 50 --seed 999
& $python inference.py --model rl --checkpoint checkpoints/rl_expert.pt --episodes 50 --seed 999
```

Для короткого прогона замените `--episodes 50 --seed 999` на `--episodes 1 --seed 42`. Лимит шагов и допуск до цели можно изменить флагами `--episode-length 300 --success-dist 0.04`. На CPU траектории могут отличаться от исходных. Датасеты для запуска не нужны.
