document.addEventListener('DOMContentLoaded', () => {
    // UI Elements
    const loginSection = document.getElementById('login-section');
    const verificationSection = document.getElementById('verification-section');
    const successSection = document.getElementById('success-section');
    const loginForm = document.getElementById('login-form');
    const errorMsg = document.getElementById('error-message');
    const loginBtnText = document.querySelector('#login-btn span');
    const loginSpinner = document.getElementById('login-spinner');
    const timeLeftDisplay = document.getElementById('time-left-display');
    const verifyStatus = document.getElementById('verify-status');
    const progressCircle = document.querySelector('.progress-ring__circle');

    // Socket.io instance
    let socket = null;
    let timerInterval = null;
    
    // Timer circle setup
    const radius = progressCircle.r.baseVal.value;
    const circumference = radius * 2 * Math.PI;
    progressCircle.style.strokeDasharray = `${circumference} ${circumference}`;
    progressCircle.style.strokeDashoffset = 0;

    function setProgress(percent) {
        const offset = circumference - percent / 100 * circumference;
        progressCircle.style.strokeDashoffset = offset;
    }

    loginForm.addEventListener('submit', async (e) => {
        e.preventDefault();
        
        const username = document.getElementById('username').value;
        const password = document.getElementById('password').value;

        // Reset UI
        errorMsg.classList.add('hidden');
        loginBtnText.classList.add('hidden');
        loginSpinner.classList.remove('hidden');

        try {
            // Send login request to Node.js backend
            const response = await fetch('http://localhost:3000/api/login', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({ username, password })
            });

            const data = await response.json();

            if (data.success) {
                // Show Verification Screen
                handleVerificationFlow(data.requestId, data.expiresAt);
            } else {
                // Show error
                errorMsg.textContent = data.message;
                errorMsg.classList.remove('hidden');
                resetLoginButton();
            }
        } catch (error) {
            console.error('Login error:', error);
            errorMsg.textContent = 'Sunucuya bağlanılamadı. Lütfen Node.js sunucusunun çalıştığından emin olun.';
            errorMsg.classList.remove('hidden');
            resetLoginButton();
        }
    });

    function resetLoginButton() {
        loginBtnText.classList.remove('hidden');
        loginSpinner.classList.add('hidden');
    }

    function handleVerificationFlow(requestId, expiresAt) {
        // Switch screens
        loginSection.classList.add('hidden');
        verificationSection.classList.remove('hidden');
        verificationSection.classList.add('fade-in');

        // Connect to Socket.io
        socket = io('http://localhost:3000');

        socket.on('connect', () => {
            console.log('Connected to socket server');
            verifyStatus.textContent = "Bağlantı kuruldu, onay bekleniyor...";
            // Join the specific request room
            socket.emit('join_request', { requestId });
        });

        // Handle Socket Events
        socket.on('login_approved', () => {
            console.log('Login approved!');
            showSuccessScreen();
        });

        socket.on('login_rejected', () => {
            console.log('Login rejected!');
            showErrorReturnToLogin("Giriş talebi mobil cihazdan reddedildi.");
        });

        socket.on('login_expired', () => {
            console.log('Login expired!');
            showErrorReturnToLogin("Onay süresi doldu. Lütfen tekrar giriş yapın.");
        });

        socket.on('timer_tick', (data) => {
            if (data.requestId === requestId) {
                const totalDurationMs = 60000;
                timeLeftDisplay.textContent = data.secondsRemaining;
                
                // Calculate percentage for the SVG circle based on remaining seconds
                const timeRemainingMs = data.secondsRemaining * 1000;
                const percentage = (timeRemainingMs / totalDurationMs) * 100;
                setProgress(percentage);
            }
        });

        socket.on('disconnect', () => {
            verifyStatus.textContent = "Sunucu bağlantısı koptu.";
        });
    }

    function showSuccessScreen() {
        verificationSection.classList.add('hidden');
        successSection.classList.remove('hidden');
        successSection.classList.add('fade-in');
        
        // Disconnect socket since we're done
        if (socket) socket.disconnect();
    }

    function showErrorReturnToLogin(message) {
        verificationSection.classList.add('hidden');
        loginSection.classList.remove('hidden');
        errorMsg.textContent = message;
        errorMsg.classList.remove('hidden');
        resetLoginButton();
        
        if (socket) socket.disconnect();
    }
});
