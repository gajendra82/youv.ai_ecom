(function () {
  'use strict';

  /**
   * Opens Razorpay Checkout.js and returns a Promise that resolves with
   * { razorpay_payment_id, razorpay_order_id, razorpay_signature }.
   */
  window.openRazorpayCheckout = function (optionsJson) {
    var options =
      typeof optionsJson === 'string' ? JSON.parse(optionsJson) : optionsJson;

    return new Promise(function (resolve, reject) {
      if (typeof Razorpay === 'undefined') {
        reject({
          code: 'SDK_NOT_LOADED',
          description: 'Razorpay Checkout.js failed to load',
        });
        return;
      }

      var opts = Object.assign({}, options, {
        handler: function (response) {
          resolve(response);
        },
        modal: {
          ondismiss: function () {
            reject({
              code: 'USER_CANCELLED',
              description: 'Payment cancelled by user',
            });
          },
        },
      });

      var rzp = new Razorpay(opts);

      rzp.on('payment.failed', function (response) {
        var err = (response && response.error) || {
          description: 'Payment failed',
        };
        reject(err);
      });

      rzp.on('payment.external_wallet', function (response) {
        console.log('[Razorpay:Web] External wallet selected:', response);
      });

      rzp.open();
    });
  };
})();
