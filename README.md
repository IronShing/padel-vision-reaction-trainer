# Padel Vision & Reaction Trainer

A lightweight, single-file React app that guides you through professional vision drills designed for padel and racket sports. Build tracking, depth shifts, peripheral awareness, decisional speed, and balance-linked gaze stability.

## Features

- **5 Professional Vision Drills**:
  1. **Ball Tracking (Eyes Only)**: Smooth pursuit training for rally tracking
  2. **Near-Far Focus Switch**: Accommodation and depth perception
  3. **Peripheral Awareness**: Color/number cues for peripheral vision
  4. **Dynamic Choice (Ball Drops)**: Decision speed and saccadic training
  5. **Balance + Visual Fixation**: Vestibular balance with gaze stability

- **Interactive Session Builder**: Select which drills to include in your training session
- **Smart Timer**: Adjustable duration per drill (+/- 5s controls)
- **Progress Tracking**: Overall session progress bar and per-drill countdown
- **Voice Coaching**: Optional Web Speech API integration for audio cues
- **Fully Offline**: No external dependencies, works completely offline
- **Mobile-Friendly**: Responsive design with Tailwind CSS

## Quick Start

### Prerequisites

- Node.js (v18 or higher)
- npm or yarn

### Installation

1. Clone the repository:
```bash
git clone <your-repo-url>
cd padel-vision-reaction-trainer
```

2. Install dependencies:
```bash
npm install
```

3. Start the development server:
```bash
npm run dev
```

4. Open your browser and navigate to `http://localhost:5173` (or the URL shown in terminal)

### Build for Production

```bash
npm run build
```

The production-ready files will be in the `dist` directory.

## Usage

1. **Select Drills**: Choose which vision drills you want to include in your session
2. **Run Session**: Click "Start" to begin your training
3. **Voice Coach**: Toggle the voice coach for audio cues during exercises
4. **Adjust Duration**: Use +5s/-5s buttons to modify drill duration on the fly
5. **Navigation**: Use Prev/Next buttons to skip between drills manually

## How It Works

Each drill includes:
- **Inline SVG visualization**: Animated graphics to guide your training
- **Step-by-step instructions**: Clear, concise guidance for proper technique
- **Timed intervals**: Default 60 seconds per drill (adjustable)
- **Progress tracking**: Visual feedback on your session progress

## Technology Stack

- **React 18**: Modern React with hooks
- **Vite**: Lightning-fast build tool
- **Tailwind CSS**: Utility-first styling
- **Web Speech API**: Optional voice coaching

## Browser Compatibility

- Works in all modern browsers (Chrome, Firefox, Safari, Edge)
- Voice coaching requires Web Speech API support (Chrome recommended)

## License

MIT

## Credits

Built for Saheb · Works offline · No data leaves your browser.
