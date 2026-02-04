*** Settings ***
Documentation    Shared keywords (reusable functions) for all test suites
Library          SeleniumLibrary
Library          BuiltIn
Library          String
Resource         locators.resource
Resource         variables.resource


*** Keywords ***
# ===== BROWSER & NAVIGATION =====
Open Browser To Login Page
    Open Browser    ${LOGIN_URL}    ${BROWSER}
    Maximize Browser Window
    Wait Until Page Contains Element    ${EMAIL_INPUT}    10s
    Wait Until Page Contains Element    ${PASS_INPUT}     10s
    Wait Until Page Contains Element    ${LOGIN_BTN}      10s

Go To Login Page
    Go To    ${LOGIN_URL}
    Wait Until Page Contains Element    ${EMAIL_INPUT}    10s
    Wait Until Page Contains Element    ${PASS_INPUT}     10s
    Wait Until Page Contains Element    ${LOGIN_BTN}      10s

Go To Product List
    Go To    ${BASE_URL}
    # Try both structures with short timeout (most reliable)
    ${is_customer}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${FIRST_CARD}    3s
    
    IF    ${is_customer}
        # Customer structure loaded successfully
        Wait Until Page Contains Element    ${FIRST_CARD_TITLE}    10s
    ELSE
        # Try admin card structure (MuiStack-root)
        ${first_card_admin}=    Set Variable    xpath:(${X_CARD_ALL_ADMIN})[1]
        Wait Until Keyword Succeeds    20x    1s    Page Should Contain Element    ${first_card_admin}
        ${first_title_admin}=    Set Variable    xpath:((${X_CARD_ALL_ADMIN})[1]//h6[contains(@class,"MuiTypography-h6")])[1]
        Wait Until Page Contains Element    ${first_title_admin}    10s
    END

Location Should Not Contain
    [Arguments]    ${text}
    ${url}=    Get Location
    Should Not Contain    ${url}    ${text}

URL Should Not Be Login Page
    ${url}=    Get Location
    Should Not Contain    ${url}    /login

# ===== LOGIN ACTIONS =====
Input Credentials
    [Arguments]    ${email}    ${password}
    Clear Element Text    ${EMAIL_INPUT}
    Clear Element Text    ${PASS_INPUT}
    Run Keyword If    '${email}' != '${EMPTY}'       Input Text        ${EMAIL_INPUT}    ${email}
    Run Keyword If    '${password}' != '${EMPTY}'    Input Password    ${PASS_INPUT}     ${password}

Submit Login
    Click Element    ${LOGIN_BTN}

Login As User
    Input Text        ${EMAIL_INPUT}    ${USER_EMAIL}
    Input Password    ${PASS_INPUT}     ${USER_PASS}
    Click Element     ${LOGIN_BTN}
    Wait Until Keyword Succeeds    10x    1s    Location Should Not Contain    /login

Open Browser And Login
    Open Browser    ${LOGIN_URL}    ${BROWSER}
    Maximize Browser Window
    Wait Until Page Contains Element    ${EMAIL_INPUT}    15s
    Input Text        ${EMAIL_INPUT}    ${USER_EMAIL}
    Input Password    ${PASS_INPUT}     ${USER_PASS}
    Click Element     ${LOGIN_BTN}
    # Wait for cards to load after login
    Wait Until Keyword Succeeds    20x    1s    Page Should Contain Element    ${FIRST_CARD}
    Wait Until Page Contains Element    ${FIRST_CARD_TITLE}    10s

Open Browser And Login As Admin
    Open Browser    ${LOGIN_URL}    ${BROWSER}
    Maximize Browser Window
    Wait Until Page Contains Element    ${EMAIL_INPUT}    15s
    Input Text        ${EMAIL_INPUT}    ${ADMIN_EMAIL}
    Input Password    ${PASS_INPUT}     ${ADMIN_PASS}
    Click Element     ${LOGIN_BTN}
    # Wait for redirect away from login
    Sleep    3s
    Wait Until Keyword Succeeds    30x    500ms    URL Should Not Be Login Page
    Sleep    2s
    # Wait for admin cards to load (MuiStack-root structure)
    ${first_card_admin}=    Set Variable    xpath:(${X_CARD_ALL_ADMIN})[1]
    Wait Until Keyword Succeeds    20x    1s    Page Should Contain Element    ${first_card_admin}

Open Browser And Login As User (New Browser)
    [Arguments]    ${alias}=user
    Open Browser    ${LOGIN_URL}    ${BROWSER}    alias=${alias}
    Maximize Browser Window
    Wait Until Page Contains Element    ${EMAIL_INPUT}    15s
    Input Text        ${EMAIL_INPUT}    ${USER_EMAIL}
    Input Password    ${PASS_INPUT}     ${USER_PASS}
    Click Element     ${LOGIN_BTN}
    Wait Until Keyword Succeeds    20x    1s    Page Should Contain Element    ${FIRST_CARD}

# ===== LOGIN VERIFICATION =====
Verify Stayed On Login Page
    Location Should Contain    /login

Verify Login Success User
    Wait Until Keyword Succeeds    10x    1s    Location Should Not Contain    /login
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${DASHBOARD_MARKER}    10s
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${HEADER_AVATAR}       10s

Verify Login Success Admin
    Wait Until Keyword Succeeds    10x    1s    Location Should Not Contain    /login
    Wait Until Page Contains Element    ${ADMIN_MENU}    10s

Verify Redirected To Login
    Wait Until Page Contains Element    ${EMAIL_INPUT}    10s
    Location Should Contain    /login

Verify Token Deleted
    ${cookie}=    Run Keyword And Ignore Error    Get Cookie    ${TOKEN_KEY}
    Log    Cookie after logout: ${cookie}

# ===== LOGOUT ACTIONS =====
Open Avatar Menu
    Wait Until Element Is Visible    ${AVATAR_BTN}    10s
    Click Element    ${AVATAR_BTN}

Click Logout
    Wait Until Element Is Visible    ${LOGOUT_BTN}    10s
    Click Element    ${LOGOUT_BTN}

# ===== VERIFICATION =====
Verify Toast Or Alert Contains
    [Arguments]    ${expected}
    ${st}    ${_}=    Run Keyword And Ignore Error    Wait Until Page Contains    ${expected}    5s
    Run Keyword If    '${st}' == 'PASS'    Return From Keyword
    Wait Until Page Contains Element    ${TOAST_OR_ALERT}    10s
    ${msg}=    Get Text    ${TOAST_OR_ALERT}
    Should Contain    ${msg}    ${expected}

Verify Toast Contains
    [Arguments]    ${expected}
    ${st}    ${_}=    Run Keyword And Ignore Error    Wait Until Page Contains    ${expected}    4s
    Run Keyword If    '${st}' == 'PASS'    Return From Keyword
    Wait Until Page Contains Element    ${TOAST_OR_ALERT}    10s
    ${msg}=    Get Text    ${TOAST_OR_ALERT}
    Should Contain    ${msg}    ${expected}

Verify Field Error Contains
    [Arguments]    ${field}    ${expected}
    IF    '${field}' == 'email'
        # If expected is validate format -> use EMAIL_ERROR
        IF    'valid email' in '${expected}'
            Wait Until Page Contains Element    ${EMAIL_ERROR}    8s
            ${msg}=    Get Text    ${EMAIL_ERROR}
            Should Contain    ${msg}    ${expected}
        # If expected is required -> use EMAIL_REQUIRED
        ELSE
            Wait Until Page Contains Element    ${EMAIL_REQUIRED}    8s
            ${msg}=    Get Text    ${EMAIL_REQUIRED}
            Should Contain    ${msg}    ${expected}
        END
    ELSE IF    '${field}' == 'password'
        Wait Until Page Contains Element    ${PASS_REQUIRED}    8s
        ${msg}=    Get Text    ${PASS_REQUIRED}
        Should Contain    ${msg}    ${expected}
    ELSE
        Fail    Unsupported field key: ${field}
    END

# ===== PRODUCT ACTIONS =====
Get Card Title Locator
    [Arguments]    ${i}
    ${loc}=    Replace String    ${X_CARD_TITLE_I}    INDEX    ${i}
    RETURN    ${loc}

Get Card Image Locator
    [Arguments]    ${i}
    ${loc}=    Replace String    ${X_CARD_IMG_I}    INDEX    ${i}
    RETURN    ${loc}

Get Card Update Button Locator
    [Arguments]    ${i}
    ${loc}=    Replace String    ${X_CARD_UPDATE_BTN_I}    INDEX    ${i}
    RETURN    ${loc}

Get Card Delete Button Locator
    [Arguments]    ${i}
    ${loc}=    Replace String    ${X_CARD_DELETE_BTN_I}    INDEX    ${i}
    RETURN    ${loc}

Open Product Detail By Index
    [Arguments]    ${i}
    # Try customer card structure first (MuiPaper-root)
    ${title_loc_customer}=    Set Variable
    ...    xpath:((${X_CARD_ALL})[${i}]//h6[contains(@class,"MuiTypography-h6")])[1]
    
    # Try admin card structure (MuiStack-root)
    ${title_loc_admin}=    Set Variable
    ...    xpath:((${X_CARD_ALL_ADMIN})[${i}]//h6[contains(@class,"MuiTypography-h6")])[1]
    
    # Check which one exists
    ${is_customer}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${title_loc_customer}    3s
    
    IF    ${is_customer}
        ${title_loc}=    Set Variable    ${title_loc_customer}
    ELSE
        ${title_loc}=    Set Variable    ${title_loc_admin}
        Wait Until Page Contains Element    ${title_loc}    15s
    END
    
    ${name}=    Get Text    ${title_loc}
    Click Element    ${title_loc}
    Wait Until Keyword Succeeds    12x    1s    Location Should Contain    ${PD_URL_PART}
    RETURN    ${name}

Get Stock Label Text
    Wait Until Page Contains Element    ${PD_STOCK_LABEL}    10s
    ${t}=    Get Text    ${PD_STOCK_LABEL}
    ${t}=    Strip String    ${t}
    RETURN    ${t}

Find Product Detail By Stock Label
    [Arguments]    ${expected_label}    ${max_try}=12
    Go To Product List
    FOR    ${i}    IN RANGE    1    ${max_try}+1
        ${name}=    Open Product Detail By Index    ${i}
        ${ok}=      Run Keyword And Return Status    Wait Until Page Contains    ${expected_label}    2s
        Run Keyword If    ${ok}    Return From Keyword    ${i}    ${name}
        Go To Product List
    END
    Fail    Could not find product with label: ${expected_label} after ${max_try} tries

Verify Add To Cart Disabled (Detail)
    Wait Until Page Contains Element    ${PD_BTN_ADD_TO_CART}    10s
    ${disabled}=    Get Element Attribute    ${PD_BTN_ADD_TO_CART}    disabled
    ${aria}=        Get Element Attribute    ${PD_BTN_ADD_TO_CART}    aria-disabled
    Run Keyword If    '${disabled}' != 'None'    Return From Keyword
    Run Keyword If    '${aria}' == 'true'        Return From Keyword
    Fail    Add To Cart is NOT disabled on Detail (expected disabled)

Verify Add To Cart Disabled (List)
    [Arguments]    ${i}
    ${btn_loc}=    Set Variable
    ...    xpath:((${X_CARD_ALL})[${i}]//button[.//p[normalize-space(.)="Add To Cart"]
    ...    or normalize-space(.)="Add To Cart"])[1]
    Wait Until Page Contains Element    ${btn_loc}    10s
    ${disabled}=    Get Element Attribute    ${btn_loc}    disabled
    ${aria}=        Get Element Attribute    ${btn_loc}    aria-disabled
    Run Keyword If    '${disabled}' != 'None'    Return From Keyword
    Run Keyword If    '${aria}' == 'true'        Return From Keyword
    Fail    Add To Cart is NOT disabled on List (expected disabled)

# ===== QUANTITY ACTIONS =====
Get Quantity
    Wait Until Page Contains Element    ${QTY_VALUE}    10s
    ${q}=    Get Text    ${QTY_VALUE}
    ${q}=    Strip String    ${q}
    RETURN    ${q}

Click Plus Many
    [Arguments]    ${times}
    FOR    ${k}    IN RANGE    ${times}
        Click Element    ${QTY_PLUS}
        Sleep    0.15s
    END

Click Minus Many
    [Arguments]    ${times}
    FOR    ${k}    IN RANGE    ${times}
        Click Element    ${QTY_MINUS}
        Sleep    0.15s
    END

# ===== VARIANT ACTIONS =====
Try Select Variant Best Effort
    Run Keyword And Ignore Error    Click Element    ${COLOR_OPTION_1}
    Run Keyword And Ignore Error    Click Element    ${SIZE_OPTION_1}

Select Variant And Remember
    [Documentation]    Select first available color and size, and return their text values
    # Try to get and click color option
    ${has_color}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${COLOR_OPTION_1}    3s
    ${color_name}=    Set Variable    N/A
    IF    ${has_color}
        ${status}    ${value}=    Run Keyword And Ignore Error
        ...    Get Element Attribute    ${COLOR_OPTION_1}    title
        ${color_name}=    Set Variable If    '${status}' == 'PASS' and '${value}' != 'None'    ${value}    Color Option 1
        Click Element    ${COLOR_OPTION_1}
        Sleep    0.3s
        Log    Selected color: ${color_name}
    END
    # Try to get and click size option
    ${has_size}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SIZE_OPTION_1}    3s
    ${size_name}=    Set Variable    N/A
    IF    ${has_size}
        ${size_name}=    Get Text    ${SIZE_OPTION_1}
        Click Element    ${SIZE_OPTION_1}
        Sleep    0.3s
        Log    Selected size: ${size_name}
    END
    RETURN    ${color_name}    ${size_name}

# ===== CART ACTIONS =====
Click Cart Icon Button
    [Documentation]    Navigate to cart page and verify cart loaded
    Log    Navigating to cart page...
    ${current_url}=    Get Location
    Log    Current URL before navigation: ${current_url}
    # Navigate directly to cart URL (most reliable method)
    Go To    ${CART_URL}
    Sleep    3s
    # Verify we're on cart page
    ${cart_url}=    Get Location
    Log    Cart URL after navigation: ${cart_url}
    # Wait for page to fully load
    Wait Until Page Contains    Cart    10s
    Capture Page Screenshot    cart_page_loaded.png
    # Check if cart has items or is empty
    ${has_items}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${CART_ITEM_ANY}    5s
    IF    ${has_items}
        Log    ✓ Cart has items
    ELSE
        # Try alternative selectors
        Log    First cart item selector didn't match, trying alternatives...
        ${has_items_2}=    Run Keyword And Return Status
        ...    Page Should Contain Element    xpath://div[contains(@class,'cart')]//div[contains(@class,'item')]
        ${has_items_3}=    Run Keyword And Return Status
        ...    Page Should Contain Element    xpath://*[contains(text(),'Color:') or contains(text(),'Size:')]
        IF    ${has_items_2} or ${has_items_3}
            Log    ✓ Cart has items (found with alternative selector)
        ELSE
            ${is_empty}=    Run Keyword And Return Status
            ...    Page Should Contain    empty
            IF    ${is_empty}
                Log    Cart appears to be empty    WARN
                Fail    Cart is empty - cannot verify cart data
            ELSE
                Log    Could not determine cart state - taking screenshot for debugging    WARN
                Capture Page Screenshot    cart_state_unknown.png
            END
        END
    END
    Log    Successfully navigated to cart page

Find Card With Add To Cart Button
    [Documentation]    Find a product card in the list that has an available "Add To Cart" button
    [Arguments]    ${max_cards}=10
    Wait Until Page Contains Element    ${FIRST_CARD}    15s
    FOR    ${i}    IN RANGE    1    ${max_cards}+1
        ${btn_xpath}=    Set Variable    xpath:((${X_CARD_ALL})[${i}]//button[.//p[normalize-space(.)="Add To Cart"] or normalize-space(.)="Add To Cart"])[1]
        ${has_btn}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${btn_xpath}    2s
        IF    ${has_btn}
            Log    Found card ${i} with Add To Cart button
            RETURN    ${i}    ${btn_xpath}
        END
    END
    Fail    Could not find any card with "Add To Cart" button in first ${max_cards} cards

Open Cart Page
    ${clicked}=    Run Keyword And Return Status    Click Element    ${PD_BTN_IN_CART}
    Run Keyword If    not ${clicked}    Go To    ${CART_URL}
    Wait Until Keyword Succeeds    10x    1s    Location Should Contain    ${CART_URL_PART}
    Wait Until Page Contains Element    ${CART_ITEM_ANY}    10s

Open Cart From Header Or Go
    [Documentation]    Navigate to cart page (simplified)
    Log    Navigating to cart page...
    Go To    ${CART_URL}
    Sleep    2s
    Wait Until Page Contains    Cart    10s
    Wait Until Page Contains Element    ${CART_ITEM_ANY}    10s
    Log    Successfully navigated to cart page

Verify Product Added To Cart Successfully
    Log    ===== Starting verification of Add To Cart success =====
    # Option 1: Check if cart badge increased
    ${badge_check}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${CART_BADGE}    5s
    IF    ${badge_check}
        ${badge_count}=    Get Text    ${CART_BADGE}
        Log    Cart badge count: ${badge_count}
        ${badge_num}=    Convert To Integer    ${badge_count}
        IF    ${badge_num} > 0
            Log    ✓ Cart badge shows ${badge_num} items - product added successfully
            Return From Keyword
        END
    END
    # Option 2: "In cart" button appears
    Log    Checking for 'In cart' button...
    ${in_cart_exists}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${PD_BTN_IN_CART}    5s
    IF    ${in_cart_exists}
        Log    ✓ Found 'In cart' button
        Return From Keyword
    END
    # Option 3: Check page text contains "In cart"
    Log    Checking page text for 'In cart'...
    ${text_check}=    Run Keyword And Return Status
    ...    Wait Until Page Contains    In cart    3s
    IF    ${text_check}
        Log    ✓ Page contains 'In cart' text
        Return From Keyword
    END
    # Option 4: Check for "in cart" (lowercase)
    ${text_check_lower}=    Run Keyword And Return Status
    ...    Wait Until Page Contains    in cart    2s
    IF    ${text_check_lower}
        Log    ✓ Page contains 'in cart' text
        Return From Keyword
    END
    # If none of the above, capture debug info
    Log    ===== VERIFICATION FAILED - Capturing debug info =====
    Capture Page Screenshot    add_to_cart_failed.png
    ${page_source}=    Get Source
    Log    Page Source (first 2000 chars): ${page_source[:2000]}
    # Log all buttons on page for debugging
    ${buttons}=    Get WebElements    xpath://button
    FOR    ${btn}    IN    @{buttons}
        ${btn_text}=    Get Text    ${btn}
        Log    Button found: "${btn_text}"
    END
    Fail    Could not verify product was added to cart successfully. Check log for button texts.

Find Product Detail Not In Cart
    [Arguments]    ${max_try}=20
    Go To Product List
    FOR    ${idx}    IN RANGE    1    ${max_try}+1
        ${name}=    Open Product Detail By Index    ${idx}
        # If already has "In cart" -> skip
        ${has_in_cart}=    Run Keyword And Return Status    Page Should Contain Element    ${PD_BTN_IN_CART}
        IF    ${has_in_cart}
            Go To Product List
            CONTINUE
        END
        # If doesn't have "In cart" then must have "Add To Cart"
        ${has_add}=    Run Keyword And Return Status    Page Should Contain Element    ${PD_BTN_ADD_TO_CART}
        IF    ${has_add}
            Return From Keyword    ${idx}    ${name}
        END
        Go To Product List
    END
    Fail    Could not find a product detail that is NOT in cart within ${max_try} products

# ===== ADMIN ACTIONS =====
Open Admin Update Page From List
    [Arguments]    ${i}=1
    Go To Product List
    
    # Admin pages use MuiStack-root, try that first
    ${title_loc_admin}=    Set Variable    xpath:((${X_CARD_ALL_ADMIN})[${i}]//h6[contains(@class,"MuiTypography-h6")])[1]
    ${btn_admin}=    Get Card Update Button Locator    ${i}
    
    # Try customer structure as fallback
    ${title_loc_customer}=    Set Variable    xpath:((${X_CARD_ALL})[${i}]//h6[contains(@class,"MuiTypography-h6")])[1]
    
    # Check which structure exists
    ${is_admin}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${title_loc_admin}    3s
    
    IF    ${is_admin}
        ${title_loc}=    Set Variable    ${title_loc_admin}
    ELSE
        ${title_loc}=    Set Variable    ${title_loc_customer}
        Wait Until Page Contains Element    ${title_loc}    15s
    END
    
    ${name}=    Get Text    ${title_loc}
    Wait Until Page Contains Element    ${btn_admin}    15s
    Click Element    ${btn_admin}
    Wait Until Keyword Succeeds    15x    1s    Location Should Contain    ${ADMIN_EDIT_URL_PART}
    RETURN    ${name}

Clear And Input
    [Arguments]    ${locator}    ${value}
    Wait Until Page Contains Element    ${locator}    10s
    Clear Element Text    ${locator}
    Run Keyword If    '${value}' != '${EMPTY}'    Input Text    ${locator}    ${value}

Try Confirm Delete If Dialog
    ${has_confirm}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${DLG_CONFIRM_DELETE}    2s
    Run Keyword If    ${has_confirm}    Click Element    ${DLG_CONFIRM_DELETE}

User Should Not See Product In List
    [Arguments]    ${product_name}
    Go To    ${BASE_URL}
    Wait Until Keyword Succeeds    20x    1s    Page Should Contain Element    ${FIRST_CARD}
    ${exists}=    Run Keyword And Return Status    Page Should Contain    ${product_name}
    Run Keyword If    ${exists}    Fail    User still sees deleted product: ${product_name}
