let duration = 3; 
let interval;
let animationFrame;
let startTime;

window.addEventListener('message', function(e) {
    const progressContainer = document.getElementById("progress-container");
    const progressText = document.getElementById("progress-text");
    const progressFill = document.getElementById("progress-fill");
    const progressTime = document.getElementById("progress-time");

    if (e.data.action === "startProgress") {
        progressContainer.style.display = "block";
        progressText.innerText = e.data.text;
        progressFill.style.width = "0%";
        progressTime.innerText = "0s / " + duration + "s";

        progressFill.style.background = "#4287f5";

        document.getElementById('seatbelt-fast').pause(); document.getElementById('seatbelt-fast').currentTime = 0;
        document.getElementById('seatbelt-unfast').pause(); document.getElementById('seatbelt-unfast').currentTime = 0;

        if (e.data.sound === 'fast') document.getElementById('seatbelt-fast').play();
        else if (e.data.sound === 'unfast') document.getElementById('seatbelt-unfast').play();

        clearInterval(interval);
        cancelAnimationFrame(animationFrame);

        let progress = 0;
        startTime = performance.now();

        function animate(now) {
            let elapsed = (now - startTime) / 1000;
            let percent = Math.min((elapsed / duration) * 100, 100);
            progressFill.style.width = percent + "%";

            if (elapsed < duration) animationFrame = requestAnimationFrame(animate);
            else setTimeout(() => { progressContainer.style.display = "none"; }, 300);
        }
        animationFrame = requestAnimationFrame(animate);

        interval = setInterval(() => {
            progress++;
            progressTime.innerText = progress + "s / " + duration + "s";
            if (progress >= duration) clearInterval(interval);
        }, 1000);
    }

    if (e.data.action === "cancelProgress") {
        progressText.innerText = "Canceled";
        progressFill.style.background = "#ff4040";
        clearInterval(interval);
        cancelAnimationFrame(animationFrame);
        setTimeout(() => { progressContainer.style.display = "none"; }, 300);
    }
});
