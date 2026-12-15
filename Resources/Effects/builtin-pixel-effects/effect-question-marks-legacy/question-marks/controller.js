import { numberProperty } from "../face-frame.ts";
import { headPlaneCssMatrix } from "../head-attachment.ts";
import { questionMarkPlanes } from "../question-marks-pose.ts";
const NS = "http://www.w3.org/2000/svg";
export default function mount({ root, input, viewport, props: initialProps }) {
  const { width, height } = viewport;
  const canvas = root.querySelector("canvas");
  canvas.width = width;
  canvas.height = height;
  const context = canvas.getContext("2d");
  const marksRoot = root.querySelector(".marks");
  let props = initialProps || {};
  const marks = Array.from({ length: 5 }, () => {
    const card = document.createElement("div");
    card.className = "question-card";
    const svg = document.createElementNS(NS, "svg");
    svg.setAttribute("viewBox", "-50 -50 100 110");
    const mark = document.createElementNS(NS, "g");
    const shadow = document.createElementNS(NS, "use");
    shadow.setAttribute("href", "#question-art");
    shadow.setAttribute("transform", "translate(1.8 3)");
    shadow.setAttribute("fill", "black");
    shadow.setAttribute("stroke", "black");
    shadow.setAttribute("stroke-width", "2.4");
    shadow.setAttribute("stroke-linejoin", "round");
    const foreground = document.createElementNS(NS, "use");
    foreground.setAttribute("href", "#question-art");
    foreground.setAttribute("fill", "rgb(255 234.6 76.5)");
    foreground.setAttribute("stroke", "black");
    foreground.setAttribute("stroke-width", "2.4");
    foreground.setAttribute("stroke-linejoin", "round");
    // Cover the inner half of the outline to keep a 1.2-unit outer band.
    const fill = document.createElementNS(NS, "use");
    fill.setAttribute("href", "#question-art");
    fill.setAttribute("fill", "rgb(255 234.6 76.5)");
    mark.append(shadow, foreground, fill);
    svg.append(mark);
    card.append(svg);
    marksRoot.append(card);
    return card;
  });
  return {
    update({ props: nextProps }) {
      props = nextProps || {};
    },
    render({ timeSeconds, faceAnalysis }) {
      context.clearRect(0, 0, width, height);
      context.drawImage(input, 0, 0, width, height);
      const data = faceAnalysis;
      const planes = questionMarkPlanes(
        data?.landmarks?.[0],
        data?.matrices?.[0],
        width,
        height,
        timeSeconds,
        props,
      );
      const size = numberProperty(props, "size", 44);
      if (!planes || size === 0) {
        marksRoot.style.display = "none";
        return;
      }
      marksRoot.style.display = "block";
      marks.forEach((card, i) => {
        const plane = planes[i];
        card.style.display = plane ? "block" : "none";
        if (plane) card.style.transform = headPlaneCssMatrix(plane.homography);
      });
    },
    dispose() {
      root.querySelector(".stage").remove();
    },
  };
}
