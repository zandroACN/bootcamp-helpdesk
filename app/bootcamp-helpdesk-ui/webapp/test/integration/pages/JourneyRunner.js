sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"bootcamphelpdeskui/bootcamphelpdeskui/test/integration/pages/TicketsList.gen",
	"bootcamphelpdeskui/bootcamphelpdeskui/test/integration/pages/TicketsObjectPage.gen"
], function (JourneyRunner, TicketsListGenerated, TicketsObjectPageGenerated) {
    'use strict';

    const runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('bootcamphelpdeskui/bootcamphelpdeskui') + '/test/flp.html#app-preview',
        pages: {
			onTheTicketsListGenerated: TicketsListGenerated,
			onTheTicketsObjectPageGenerated: TicketsObjectPageGenerated
        },
        async: true
    });

    return runner;
});

