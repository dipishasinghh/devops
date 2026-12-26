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


// Save message to database
async function saveMessage() {

    const message = document.getElementById("message").value;

    if (!message.trim()) {
        alert("Please enter a message");
        return;
    }

    try {
        const response = await fetch("/api/messages", {
            method: "POST",
            headers: {
                "Content-Type": "application/json"
            },
            body: JSON.stringify({ message: message })
        });

        const data = await response.json();

        if (!response.ok) {
            throw new Error(data.error || "Save failed");
        }

        alert("Message saved successfully!");

        document.getElementById("message").value = "";

        loadMessages();

    } catch (error) {
        alert(error.message);
    }
}


// Retrieve messages from database
async function loadMessages() {

    try {
        const response = await fetch("/api/messages");
        const data = await response.json();

        const list = document.getElementById("messages");

        list.innerHTML = "";

        data.forEach(item => {

            const li = document.createElement("li");

            li.textContent = item.message;

            list.appendChild(li);

        });

    } catch (error) {
        alert("Unable to retrieve messages");
    }
}
