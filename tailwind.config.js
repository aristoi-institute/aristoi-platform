/** @type {import('tailwindcss').Config} */
export default {
	content: ['./src/**/*.{html,js,svelte,ts}'],
	theme: {
		extend: {
			// Aristoi color palette - warm, approachable, dignified
			colors: {
				// Primary - a warm, welcoming blue
				primary: {
					50: '#f0f7ff',
					100: '#e0efff',
					200: '#bae0ff',
					300: '#7cc4ff',
					400: '#36a5ff',
					500: '#0c87eb',
					600: '#006bc9',
					700: '#0055a3',
					800: '#054985',
					900: '#0a3d6e',
					950: '#072649'
				},
				// Accent - a friendly, optimistic amber
				accent: {
					50: '#fffbeb',
					100: '#fef3c7',
					200: '#fde68a',
					300: '#fcd34d',
					400: '#fbbf24',
					500: '#f59e0b',
					600: '#d97706',
					700: '#b45309',
					800: '#92400e',
					900: '#78350f',
					950: '#451a03'
				}
			},
			// Accessible font sizes with good line heights
			fontSize: {
				'simple': ['1.25rem', { lineHeight: '1.75' }],
				'simple-lg': ['1.5rem', { lineHeight: '1.6' }]
			},
			// Animation for gentle transitions
			animation: {
				'fade-in': 'fadeIn 0.3s ease-out',
				'slide-up': 'slideUp 0.3s ease-out'
			},
			keyframes: {
				fadeIn: {
					'0%': { opacity: '0' },
					'100%': { opacity: '1' }
				},
				slideUp: {
					'0%': { opacity: '0', transform: 'translateY(10px)' },
					'100%': { opacity: '1', transform: 'translateY(0)' }
				}
			}
		}
	},
	plugins: [
		require('@tailwindcss/forms')
	]
};
