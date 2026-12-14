function showPass() {
  var x = document.getElementById("ddcPass");
  if (x.type === "password") {
	x.type = "text";
  } else {
	x.type = "password";
  }
}

document.addEventListener('DOMContentLoaded', function() {
  // Run on page load
  SelectInput_custom();

  // Attach onchange event to the select element
  var dnsSelect = document.getElementById('dns');
  if (dnsSelect) {
    dnsSelect.addEventListener('change', SelectInput_custom);
  }
});


function SelectInput_custom() {
  var method = document.querySelector("#dns");
  // The custom-provider fields live in a container with class "custom"; they
  // are shown only when the "Custom Dynamic DNS Provider" option is selected.
  var service = document.querySelector(".custom");
  if (service != null) {
    if (method && method.value == 'CUSTOMDNS') {
      service.style.display = 'grid';
    } else {
      service.style.display = 'none';
    }
  }
}

document.addEventListener('DOMContentLoaded', function() {
  // Run on page load (replaces onload)
  SelectInput_params();

  // Attach onchange event (replaces inline onchange)
  var dnsSelect = document.getElementById('retrievemethod');
  if (dnsSelect) {
    dnsSelect.addEventListener('change', SelectInput_params);
  }
});


function SelectInput_params() {
  var method = document.querySelector("#retrievemethod");
  const types=['smeIF','smeCMD','web','router','if','ip','cmdv4','custom'];
  types.forEach((type)=>{
	  var service = document.querySelector(`.${type}`);
	  if (service != null) {
		  if (method.value == type) {
			 service.style.display  = 'grid';
		  } else {
			 service.style.display  = 'none';
		  }
	  }
  })
}