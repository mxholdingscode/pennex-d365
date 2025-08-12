// JavaScript source code
(function () {
    "use strict";
    if (typeof $dyn.controls.SKS_PdfViewerControl === "undefined") {
        $dyn.controls.SKS_PdfViewerControl = function (data) {
            // 'Inherit' standard control behaviours from the framework
            $dyn.ui.Control.apply(this, arguments);
            // Maintain a reference to this for safety
            var self = this;
            // Merge the auto-generated View Model ($data) with this extended View Model (self)
            $.extend(self, data);

            self.showHtml = function (data) {
                var html = $dyn.value(data.Html);
                var container = $(self.element);
                // EXF_3360_PreviewInvoiceDisappears, 2019-07-31, Start
                var allowResize = $dyn.peek(data.AllowResize);
                // EXF_3360_PreviewInvoiceDisappears, 2019-07-31, End

                container.empty();
                container.append(html);

                // EXF_3360_PreviewInvoiceDisappears, 2019-07-31, Start
                if (allowResize) {
                // EXF_3360_PreviewInvoiceDisappears, 2019-07-31, End
                    var section = container.parents('.section,.group_content').first();
                    var page = container.parents('.section-page:first');
                    section.css('overflow', 'hidden');
                    var h = section.height();
                    var w = section.width();

                    w = 1500;
                    h = 1500;

                    var frame = container.find('iframe:first');
                    console.log(w);
                    if (w < 500) {
                        setTimeout(function () {
                            frame.width(section.width()).height(360).css('border', '0px solid lightgray');
                        }, 700);
                    }
                    else {
                        frame.width(w - 60).height(h - 60).css('border', '1px solid lightgray');
                        page.height(h);
                    }

                    frame.attr('src', frame.attr('data-src'));
                    var last_w;
                    var last_h;
                    setInterval(function () {
                        var w = section.width();
                        var h = section.height();

                        w = 1500;
                        h = 1500;

                        // EXF_4573_SideBySidePDFDisplay, 2018-02-06, BEGIN
                        // Enable dragging of vertical splitter over pdf image
                        if (last_w && (w !== last_w || h !== last_h)) {
                            frame.css('pointer-events', 'none');
                        }
                        else {
                            frame.css('pointer-events', 'auto');
                        }

                        if (w !== last_w || h !== last_h) {
                            //if (w > 500 && (w != last_w || h != last_h)) {
                            // EXF_4573_SideBySidePDFDisplay, 2018-02-06, END          
                            page.height(h);
                            frame.width(w - 5).height(h - 5);
                            last_w = w;
                            last_h = h;
                        }
                    }, 1000);
                // EXF_3360_PreviewInvoiceDisappears, 2019-07-31, Start
                }
                // EXF_3360_PreviewInvoiceDisappears, 2019-07-31, End
            };

            $dyn.observe(data.Html, function () {
                self.showHtml(data);
            });

            return self;
        };

        $dyn.controls.SKS_PdfViewerControl.prototype = $dyn.extendPrototype($dyn.ui.Control.prototype, {});
    }
})();