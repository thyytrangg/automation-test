*** Settings ***
Documentation    Shared variables and configuration for all test suites


*** Variables ***
# ===== BASE URLs =====
${BASE_URL}              http://localhost:3000
${LOGIN_URL}             ${BASE_URL}/login
${CART_URL}              ${BASE_URL}/cart

# ===== BROWSER CONFIGURATION =====
${BROWSER}               Chrome

# ===== URL PARTS =====
${PD_URL_PART}           /product-details/
${CART_URL_PART}         /cart
${ADMIN_EDIT_URL_PART}   /admin

# ===== TEST CREDENTIALS =====
# Regular user account
${USER_EMAIL}            demo@gmail.com
${USER_PASS}             helloWorld@123

# Admin account
${ADMIN_EMAIL}           tranglt22406c@st.uel.edu.vn
${ADMIN_PASS}            Trang123

# Invalid credentials for testing
${WRONG_PASS}            wrong123
${INVALID_FORMAT_EMAIL}  demo123

# ===== TEXT CONSTANTS =====
${TXT_IN_STOCK}          In Stock
${TXT_OUT_OF_STOCK}      Only -1 left

# ===== TOAST/ALERT MESSAGES =====
${TOAST_ADD_CART_TEXT}   Product added to cart
${LIST_BTN_ADDED_TEXT}   Added to cart

# ===== TOKEN CONFIGURATION =====
${TOKEN_KEY}             token
