@tailwind base;
@tailwind components;
@tailwind utilities;

/* Definition of the design system. All colors, gradients, fonts, etc should be defined here. 
All colors MUST be HSL.
*/

@layer base {
  :root {
    --background: 240 100% 98%;
    --foreground: 217 91% 15%;

    --card: 0 0% 100%;
    --card-foreground: 217 91% 15%;

    --popover: 0 0% 100%;
    --popover-foreground: 217 91% 15%;

    --primary: 217 91% 35%;
    --primary-foreground: 0 0% 100%;

    --secondary: 199 89% 48%;
    --secondary-foreground: 0 0% 100%;

    --muted: 210 40% 96.1%;
    --muted-foreground: 215.4 16.3% 46.9%;

    --accent: 199 89% 48%;
    --accent-foreground: 0 0% 100%;

    --destructive: 0 84.2% 60.2%;
    --destructive-foreground: 0 0% 100%;

    --border: 214.3 31.8% 91.4%;
    --input: 214.3 31.8% 91.4%;
    --ring: 217 91% 35%;

    --radius: 0.75rem;

    --cyber-blue: 217 91% 35%;
    --cyber-cyan: 199 89% 48%;
    --cyber-dark: 217 91% 15%;
    --cyber-light: 199 100% 96%;
    
    --gradient-primary: linear-gradient(135deg, hsl(217 91% 35%), hsl(199 89% 48%));
    --gradient-card: linear-gradient(to bottom, hsl(0 0% 100%), hsl(210 40% 98%));
    
    --shadow-cyber: 0 10px 30px -10px hsl(217 91% 35% / 0.3);
    --shadow-card: 0 4px 20px -2px hsl(217 91% 35% / 0.1);

    --sidebar-background: 0 0% 98%;
    --sidebar-foreground: 240 5.3% 26.1%;
    --sidebar-primary: 240 5.9% 10%;
    --sidebar-primary-foreground: 0 0% 98%;
    --sidebar-accent: 240 4.8% 95.9%;
    --sidebar-accent-foreground: 240 5.9% 10%;
    --sidebar-border: 220 13% 91%;
    --sidebar-ring: 217.2 91.2% 59.8%;
  }

  .dark {
    --background: 217 91% 8%;
    --foreground: 210 40% 98%;

    --card: 217 91% 12%;
    --card-foreground: 210 40% 98%;

    --popover: 217 91% 12%;
    --popover-foreground: 210 40% 98%;

    --primary: 199 89% 48%;
    --primary-foreground: 0 0% 100%;

    --secondary: 217 91% 25%;
    --secondary-foreground: 0 0% 100%;

    --muted: 217 91% 15%;
    --muted-foreground: 215 20.2% 65.1%;

    --accent: 199 89% 48%;
    --accent-foreground: 0 0% 100%;

    --destructive: 0 62.8% 30.6%;
    --destructive-foreground: 210 40% 98%;

    --border: 217 91% 20%;
    --input: 217 91% 20%;
    --ring: 199 89% 48%;
    
    --cyber-blue: 217 91% 45%;
    --cyber-cyan: 199 89% 58%;
    --cyber-dark: 217 91% 8%;
    --cyber-light: 217 91% 15%;
    
    --gradient-primary: linear-gradient(135deg, hsl(217 91% 45%), hsl(199 89% 58%));
    --gradient-card: linear-gradient(to bottom, hsl(217 91% 12%), hsl(217 91% 15%));
    
    --shadow-cyber: 0 10px 30px -10px hsl(199 89% 48% / 0.3);
    --shadow-card: 0 4px 20px -2px hsl(199 89% 48% / 0.15);

    --sidebar-background: 240 5.9% 10%;
    --sidebar-foreground: 240 4.8% 95.9%;
    --sidebar-primary: 224.3 76.3% 48%;
    --sidebar-primary-foreground: 0 0% 100%;
    --sidebar-accent: 240 3.7% 15.9%;
    --sidebar-accent-foreground: 240 4.8% 95.9%;
    --sidebar-border: 240 3.7% 15.9%;
    --sidebar-ring: 217.2 91.2% 59.8%;
  }
}

@layer base {
  * {
    @apply border-border;
  }

  body {
    @apply bg-background text-foreground;
  }
}

/* Custom Animations */
@layer utilities {
  /* Floating animation */
  @keyframes float {
    0%, 100% {
      transform: translateY(0);
    }
    50% {
      transform: translateY(-10px);
    }
  }

  .animate-float {
    animation: float 3s ease-in-out infinite;
  }

  /* Pulse glow animation */
  @keyframes pulse-glow {
    0%, 100% {
      box-shadow: 0 0 5px hsl(var(--primary) / 0.5);
    }
    50% {
      box-shadow: 0 0 20px hsl(var(--primary) / 0.8), 0 0 30px hsl(var(--secondary) / 0.4);
    }
  }

  .animate-pulse-glow {
    animation: pulse-glow 2s ease-in-out infinite;
  }

  /* Bounce in animation */
  @keyframes bounce-in {
    0% {
      transform: scale(0);
      opacity: 0;
    }
    50% {
      transform: scale(1.1);
    }
    100% {
      transform: scale(1);
      opacity: 1;
    }
  }

  .animate-bounce-in {
    animation: bounce-in 0.5s ease-out forwards;
  }

  /* Ripple effect for buttons */
  .btn-ripple {
    position: relative;
    overflow: hidden;
  }

  .btn-ripple::after {
    content: '';
    position: absolute;
    width: 100%;
    height: 100%;
    top: 0;
    left: 0;
    pointer-events: none;
    background-image: radial-gradient(circle, hsl(0 0% 100% / 0.3) 10%, transparent 10.01%);
    background-repeat: no-repeat;
    background-position: 50%;
    transform: scale(10, 10);
    opacity: 0;
    transition: transform 0.5s, opacity 0.8s;
  }

  .btn-ripple:active::after {
    transform: scale(0, 0);
    opacity: 0.3;
    transition: 0s;
  }

  /* Shimmer effect */
  @keyframes shimmer {
    0% {
      background-position: -200% 0;
    }
    100% {
      background-position: 200% 0;
    }
  }

  .animate-shimmer {
    background: linear-gradient(
      90deg,
      hsl(var(--primary) / 0.1) 0%,
      hsl(var(--primary) / 0.3) 50%,
      hsl(var(--primary) / 0.1) 100%
    );
    background-size: 200% 100%;
    animation: shimmer 2s infinite;
  }

  /* Fade in animation */
  @keyframes fade-in {
    from {
      opacity: 0;
      transform: translateY(10px);
    }
    to {
      opacity: 1;
      transform: translateY(0);
    }
  }

  .animate-fade-in {
    animation: fade-in 0.5s ease-out forwards;
    opacity: 0;
  }

  /* Scale hover effect */
  .hover-scale {
    transition: transform 0.2s ease-out;
  }

  .hover-scale:hover {
    transform: scale(1.05);
  }
}