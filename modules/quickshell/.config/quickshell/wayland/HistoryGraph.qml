import QtQuick

// Filled curve of percentages, newest on the right.
Canvas {
	id: root

	required property var theme
	required property var values
	required property int samples

	width: parent.width
	height: 48
	onValuesChanged: requestPaint()

	onPaint: {
		const context = getContext("2d")
		context.reset()
		context.fillStyle = Qt.alpha(theme.colDim, 0.35)
		context.fillRect(0, 0, width, height)
		if (values.length < 2) return
		const step = width / (samples - 1)
		const left = width - (values.length - 1) * step
		const line = () => values.forEach((value, index) =>
			context.lineTo(left + index * step, (height - 2) * (1 - value / 100) + 1))
		context.beginPath()
		context.moveTo(left, height)
		line()
		context.lineTo(width, height)
		context.fillStyle = Qt.alpha(theme.colAccent, 0.3)
		context.fill()
		context.beginPath()
		line()
		context.strokeStyle = theme.colAccent
		context.lineWidth = 1.5
		context.stroke()
	}
}
