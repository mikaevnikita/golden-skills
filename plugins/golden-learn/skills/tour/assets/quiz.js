// Tour quiz component. No dependencies, works from file://.
// Markup: <div class="q" data-why="..."><p>Question</p><button data-correct>..</button><button>..</button></div>
// Options are shuffled at render, so the author's order carries no signal.
(function () {
  function shuffle(items) {
    for (let i = items.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [items[i], items[j]] = [items[j], items[i]];
    }
    return items;
  }

  function wordCount(el) {
    return el.textContent.trim().split(/\s+/).length;
  }

  document.querySelectorAll(".quiz .q").forEach(function (q, index) {
    const options = Array.from(q.querySelectorAll(":scope > button"));
    const correct = options.filter(function (b) { return b.hasAttribute("data-correct"); });
    if (correct.length !== 1) {
      console.warn("quiz: question " + (index + 1) + " needs exactly one data-correct option");
    }
    const counts = new Set(options.map(wordCount));
    if (counts.size > 1) {
      console.warn("quiz: question " + (index + 1) + " options differ in word count");
    }

    const list = document.createElement("div");
    list.className = "options";
    shuffle(options).forEach(function (b) {
      b.type = "button";
      list.appendChild(b);
    });
    q.appendChild(list);

    const feedback = document.createElement("p");
    feedback.className = "feedback";
    feedback.setAttribute("aria-live", "polite");
    q.appendChild(feedback);

    list.addEventListener("click", function (event) {
      const chosen = event.target.closest("button");
      if (!chosen || q.classList.contains("answered")) return;
      q.classList.add("answered");
      const right = chosen.hasAttribute("data-correct");
      options.forEach(function (b) {
        b.disabled = true;
        if (b.hasAttribute("data-correct")) b.classList.add("correct");
      });
      if (!right) chosen.classList.add("wrong");
      const why = q.getAttribute("data-why") || "";
      feedback.textContent = (right ? "Right. " : "Not quite. ") + why;
      feedback.classList.add(right ? "ok" : "miss");
      updateScore();
    });
  });

  function updateScore() {
    const all = document.querySelectorAll(".quiz .q");
    const answered = document.querySelectorAll(".quiz .q.answered");
    const right = document.querySelectorAll(".quiz .q .feedback.ok");
    let score = document.querySelector(".quiz-score");
    if (!score) {
      score = document.createElement("p");
      score.className = "quiz-score";
      const quiz = document.querySelector(".quiz");
      if (quiz) quiz.appendChild(score);
    }
    score.textContent = answered.length === all.length
      ? "Score: " + right.length + " / " + all.length + ". Tell the agent which ones you missed and why you chose them."
      : "";
  }
})();
