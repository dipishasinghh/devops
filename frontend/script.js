async function checkBackend() {
    try {
        const response = await fetch("/api/health");
        const data = await response.json();

        document.getElementById("result").innerText =
            data.message;

    } catch (error) {
        document.getElementById("result").innerText =
            "Backend connection failed!";
    }
}
