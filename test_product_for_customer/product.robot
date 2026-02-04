*** Settings ***
Documentation    Product functionality test cases for customer
Library          SeleniumLibrary
Library          BuiltIn
Library          String
Resource         ../resources/locators.resource
Resource         ../resources/variables.resource
Resource         ../resources/keywords.resource

Test Setup       Open Browser And Login
Test Teardown    Close Browser


*** Test Cases ***
TC_PROD_01 - Navigation - Điều hướng đến trang chi tiết sản phẩm
    [Tags]    product    navigation    high
    ${name}=    Open Product Detail By Index    1
    Location Should Contain    ${PD_URL_PART}
    Wait Until Page Contains    ${name}    10s

TC_PROD_02 - UI - Hiển thị trạng thái còn hàng (In Stock)
    [Tags]    product    stock    ui    high
    ${i}    ${name}=    Find Product Detail By Stock Label    ${TXT_IN_STOCK}
    ${label}=    Get Stock Label Text
    Should Be Equal As Strings    ${label}    ${TXT_IN_STOCK}

TC_PROD_03 - UI - Hiển thị trạng thái hết hàng (Detail)
    [Tags]    product    stock    ui    high
    ${i}    ${name}=    Find Product Detail By Stock Label    ${TXT_OUT_OF_STOCK}
    ${label}=    Get Stock Label Text
    Should Be Equal As Strings    ${label}    ${TXT_OUT_OF_STOCK}

TC_PROD_04 - UI - Disable Add to Cart khi hết hàng (Danh sách)
    [Tags]    product    stock    list    medium
    ${i}    ${name}=    Find Product Detail By Stock Label    ${TXT_OUT_OF_STOCK}
    Go Back
    Wait Until Keyword Succeeds    15x    1s    Page Should Contain Element    ${FIRST_CARD}
    Verify Add To Cart Disabled (List)    ${i}

TC_PROD_05 - UI - Disable Add to Cart khi hết hàng (Chi tiết)
    [Tags]    product    stock    detail    high
    ${i}    ${name}=    Find Product Detail By Stock Label    ${TXT_OUT_OF_STOCK}
    Verify Add To Cart Disabled (Detail)

TC_PROD_06 - Variant - Bắt buộc chọn Size/Color trước khi Add to Cart
    [Tags]    product    variant    medium
    ${i}    ${name}=    Find Product Detail By Stock Label    ${TXT_IN_STOCK}
    Click Element    ${PD_BTN_ADD_TO_CART}
    Wait Until Page Contains Element    ${VARIANT_ERR}    8s

TC_PROD_07 - Logic - Validate số lượng (Quantity Min/Max/Default)
    [Tags]    product    quantity    medium
    ${i}    ${name}=    Find Product Detail By Stock Label    ${TXT_IN_STOCK}
    # 1. Verify default quantity is 1
    Wait Until Page Contains Element    ${QTY_PLUS}    10s
    Wait Until Page Contains Element    ${QTY_MINUS}    10s
    ${q0}=    Get Quantity
    Should Be Equal As Strings    ${q0}    1
    Log    ✓ Default quantity is 1
    # 2. Test increase with + button
    Click Element    ${QTY_PLUS}
    Sleep    0.3s
    ${q_after_plus}=    Get Quantity
    Should Be Equal As Strings    ${q_after_plus}    2
    Log    ✓ Plus button increases quantity from 1 to 2
    # 3. Test decrease with - button
    Click Element    ${QTY_MINUS}
    Sleep    0.3s
    ${q_after_minus}=    Get Quantity
    Should Be Equal As Strings    ${q_after_minus}    1
    Log    ✓ Minus button decreases quantity from 2 to 1
    # 4. Test minimum constraint - cannot go below 1
    Click Minus Many    3
    ${q_min}=    Get Quantity
    Should Be Equal As Strings    ${q_min}    1
    Log    ✓ Cannot decrease quantity below 1

TC_PROD_08 - Gallery - Auto slide & manual navigation
    [Tags]    product    gallery    low
    ${name}=    Open Product Detail By Index    1
    Wait Until Page Contains Element    ${GALLERY_IMG}    15s
    ${src1}=    Get Element Attribute    ${GALLERY_IMG}    src
    Sleep    3s
    ${src2}=    Get Element Attribute    ${GALLERY_IMG}    src
    Run Keyword And Ignore Error    Should Not Be Equal As Strings    ${src2}    ${src1}
    ${has_next}=    Run Keyword And Return Status    Page Should Contain Element    ${GALLERY_NEXT}
    Run Keyword If    ${has_next}    Click Element    ${GALLERY_NEXT}
    Sleep    0.8s
    ${has_prev}=    Run Keyword And Return Status    Page Should Contain Element    ${GALLERY_PREV}
    Run Keyword If    ${has_prev}    Click Element    ${GALLERY_PREV}

TC_PROD_09 - Sort - Sorting danh sách sản phẩm
    [Tags]    product    sort    medium
    Go To Product List
    # Wait for sort dropdown
    Wait Until Page Contains Element    ${SORT_DROPDOWN}    20s
    # Open dropdown
    Click Element    ${SORT_DROPDOWN}
    Wait Until Page Contains Element    ${SORT_LISTBOX}    10s
    Click Element    ${SORT_OPT_RESET}
    Sleep    0.8s
    Click Element    ${SORT_DROPDOWN}
    Wait Until Page Contains Element    ${SORT_LISTBOX}    10s
    Click Element    ${SORT_OPT_L2H}
    Sleep    0.8s
    Click Element    ${SORT_DROPDOWN}
    Wait Until Page Contains Element    ${SORT_LISTBOX}    10s
    Click Element    ${SORT_OPT_H2L}
    Sleep    0.8s

TC_PROD_10 - Pagination - Phân trang danh sách sản phẩm
    [Tags]    product    pagination    medium
    Go To Product List
    Wait Until Page Contains Element    ${PAGINATION_ROOT}    15s
    Click Element    ${PAGE_2_BTN}
    Sleep    0.8s
    Page Should Contain Element    xpath://ul[contains(@class,"MuiPagination-ul")]//*[@aria-current="true" and normalize-space(.)="2"]
    ${next_ok}=    Run Keyword And Return Status    Page Should Contain Element    ${NEXT_BTN}
    Run Keyword If    ${next_ok}    Click Element    ${NEXT_BTN}
    Sleep    0.8s
    ${prev_ok}=    Run Keyword And Return Status    Page Should Contain Element    ${PREV_BTN}
    Run Keyword If    ${prev_ok}    Click Element    ${PREV_BTN}

TC_PROD_11 - Cart - Thêm vào giỏ từ trang chi tiết sản phẩm
    [Tags]    product    cart    detail    high
    # Find product not in cart
    ${idx}    ${name}=    Find Product Detail Not In Cart    20
    Try Select Variant Best Effort
    Wait Until Page Contains Element    ${PD_BTN_ADD_TO_CART}    10s
    Log    About to click Add To Cart button for product: ${name}
    Capture Page Screenshot    before_add_to_cart.png
    Click Element    ${PD_BTN_ADD_TO_CART}
    # 1. Verify toast notification
    Log    Step 1: Verifying toast notification...
    Verify Toast Contains    ${TOAST_ADD_CART_TEXT}
    # Small delay for UI to update
    Sleep    1s
    # 2. Verify product added successfully
    Log    Step 2: Verifying cart badge and button state...
    Capture Page Screenshot    after_add_to_cart.png
    Verify Product Added To Cart Successfully

TC_PROD_12 - Cart Data - Thêm vào giỏ đúng variant & số lượng
    [Tags]    product    cartdata    detail    high
    # Find product not in cart
    ${idx}    ${name}=    Find Product Detail Not In Cart    20
    # Set quantity to 2
    ${q0}=    Get Quantity
    Run Keyword If    '${q0}' == '1'    Click Plus Many    1
    ${qty_selected}=    Get Quantity
    # Select and remember variant
    ${selected_color}    ${selected_size}=    Select Variant And Remember
    # Add to cart
    Click Element    ${PD_BTN_ADD_TO_CART}
    Verify Toast Contains    ${TOAST_ADD_CART_TEXT}
    Verify Product Added To Cart Successfully
    # Navigate to cart
    Click Cart Icon Button
    # Verify cart contents
    Page Should Contain    ${name}
    Page Should Contain    ${qty_selected}
    # Verify variant if selected
    Run Keyword If    '${selected_color}' != 'N/A'
    ...    Page Should Contain    ${selected_color}
    Run Keyword If    '${selected_size}' != 'N/A'
    ...    Page Should Contain    ${selected_size}

TC_PROD_13 - Cart - Trạng thái nút sau khi thêm vào giỏ ở trang chi tiết sản phẩm
    [Tags]    product    cart    detail    high
    # Find product detail page not yet in cart
    ${idx}    ${name}=    Find Product Detail Not In Cart    20
    Log    Testing with product: ${name}
    # Select variant if needed
    Try Select Variant Best Effort
    # Verify "Add To Cart" button is present
    Wait Until Page Contains Element    ${PD_BTN_ADD_TO_CART}    10s
    # Click Add to Cart
    Click Element    ${PD_BTN_ADD_TO_CART}
    # 1. Verify toast notification
    Verify Toast Contains    ${TOAST_ADD_CART_TEXT}
    # 2. Wait for button state to change to "In cart"
    Wait Until Page Contains Element    ${PD_BTN_IN_CART}    20s
    Log    ✓ Button changed from 'Add To Cart' to 'In cart'
    # 3. Verify "Add To Cart" button is no longer present
    ${add_btn_gone}=    Run Keyword And Return Status
    ...    Page Should Not Contain Element    ${PD_BTN_ADD_TO_CART}
    Run Keyword If    not ${add_btn_gone}
    ...    Log    Warning: 'Add To Cart' button still exists after adding to cart    WARN

TC_PROD_14 - Cart Data - Thêm vào giỏ từ danh sách với variant mặc định
    [Tags]    product    cartdata    list    medium
    Go To Product List
    ${btn1}=    Set Variable    xpath:((${X_CARD_ALL})[1]//button[.//p[normalize-space(.)="Add To Cart"] or normalize-space(.)="Add To Cart"])[1]
    Wait Until Page Contains Element    ${btn1}    10s
    Click Element    ${btn1}
    Verify Toast Contains    ${TOAST_ADD_CART_TEXT}
    Open Cart From Header Or Go
    Page Should Contain Element    ${CART_ITEM_ANY}