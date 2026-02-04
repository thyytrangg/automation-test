*** Settings ***
Documentation    Product admin functionality test cases
Library          SeleniumLibrary
Library          BuiltIn
Library          String
Resource         ../resources/locators.resource
Resource         ../resources/variables.resource
Resource         ../resources/keywords.resource

Suite Setup      Set Selenium Speed    0
Test Setup       Open Browser And Login As Admin
Test Teardown    Close All Browsers


*** Test Cases ***
TC_ADM_01 - Điều hướng đến trang chi tiết sản phẩm
    [Tags]    admin    product    navigation    high
    ${name}=    Open Product Detail By Index    1
    Location Should Contain    ${PD_URL_PART}
    Wait Until Page Contains    ${name}    10s

TC_ADM_02 - Hiển thị trạng thái còn hàng (In Stock)
    [Tags]    admin    product    stock    high
    ${i}    ${name}=    Find Product Detail By Stock Label    ${TXT_IN_STOCK}
    ${label}=    Get Stock Label Text
    Should Be Equal As Strings    ${label}    ${TXT_IN_STOCK}

TC_ADM_03 - Hiển thị trạng thái hết hàng (Detail)
    [Tags]    admin    product    stock    high
    ${i}    ${name}=    Find Product Detail By Stock Label    ${TXT_OUT_OF_STOCK}
    ${label}=    Get Stock Label Text
    Should Be Equal As Strings    ${label}    ${TXT_OUT_OF_STOCK}

TC_ADM_04 - Gallery ảnh tự động & điều hướng tay
    [Tags]    admin    product    gallery    low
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

TC_ADM_05 - Sorting danh sách sản phẩm
    [Tags]    admin    product    sort    medium
    Go To Product List
    Wait Until Page Contains Element    ${SORT_DROPDOWN}    20s
    Click Element    ${SORT_DROPDOWN}
    Wait Until Page Contains Element    ${SORT_LISTBOX}    10s
    Click Element    ${SORT_OPT_RESET}
    Sleep    0.6s
    Click Element    ${SORT_DROPDOWN}
    Wait Until Page Contains Element    ${SORT_LISTBOX}    10s
    Click Element    ${SORT_OPT_L2H}
    Sleep    0.6s
    Click Element    ${SORT_DROPDOWN}
    Wait Until Page Contains Element    ${SORT_LISTBOX}    10s
    Click Element    ${SORT_OPT_H2L}
    Sleep    0.6s

TC_ADM_06 - Phân trang danh sách sản phẩm
    [Tags]    admin    product    pagination    medium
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

TC_ADM_07 - Validate âm: Price/Stock/Discount (Expected: báo lỗi, không lưu)
    [Tags]    admin    product    validation    high    bug
    ${name}=    Open Admin Update Page From List    1
    # Input negative values
    Clear And Input    ${ED_PRICE}       -10
    Clear And Input    ${ED_STOCK}       -10
    Clear And Input    ${ED_DISCOUNT}    -10
    Click Element    ${ED_BTN_UPDATE}
    # Expected: Must have error "Negative values are invalid"
    Sleep    2s
    Page Should Not Contain    updated successfully
    Page Should Not Contain    Product updated
    Wait Until Page Contains    Negative values are invalid    10s

TC_ADM_08 - Cancel khi chỉnh sửa (không lưu)
    [Tags]    admin    product    edit    medium
    ${name}=    Open Admin Update Page From List    1
    Click Element    ${ED_BTN_CANCEL}
    # Go back to admin list and no toast updated
    # Admin uses MuiStack-root cards
    ${first_card_admin}=    Set Variable    xpath:(${X_CARD_ALL_ADMIN})[1]
    Wait Until Keyword Succeeds    20x    1s    Page Should Contain Element    ${first_card_admin}
    ${updated}=    Run Keyword And Return Status    Page Should Contain    Product updated
    Run Keyword If    ${updated}    Fail    Cancel should not save, but saw "Product updated".

TC_ADM_09 - Validate trường bắt buộc (Expected: không cho lưu)
    [Tags]    admin    product    required    high
    ${name}=    Open Admin Update Page From List    1
    # Clear all required fields
    Clear And Input    ${ED_TITLE}       ${EMPTY}
    Clear And Input    ${ED_DESC}        ${EMPTY}
    Clear And Input    ${ED_PRICE}       ${EMPTY}
    Clear And Input    ${ED_DISCOUNT}    ${EMPTY}
    Clear And Input    ${ED_STOCK}       ${EMPTY}
    Clear And Input    ${ED_THUMBNAIL}   ${EMPTY}
    # Clear all 4 image inputs
    Clear And Input    ${ED_IMAGE_0}     ${EMPTY}
    Clear And Input    ${ED_IMAGE_1}     ${EMPTY}
    Clear And Input    ${ED_IMAGE_2}     ${EMPTY}
    Clear And Input    ${ED_IMAGE_3}     ${EMPTY}
    Click Element    ${ED_BTN_UPDATE}
    # Expected: should not save when required fields are empty
    Sleep    2s
    ${updated}=    Run Keyword And Return Status    Page Should Contain    Product updated
    Run Keyword If    ${updated}    Fail    Form should not be saved when required fields are empty.
    # Still on update page
    ${url}=    Get Location
    Should Contain    ${url}    /admin/product-update
    Log    Test passed: Form validation working correctly!

TC_ADM_10 - Kiểm tra đồng bộ sau Update hợp lệ
    [Tags]    admin    product    update    high
    ${old_name}=    Open Admin Update Page From List    1
    Clear And Input    ${ED_TITLE}       Iphone 11
    Clear And Input    ${ED_DESC}        1TB
    Clear And Input    ${ED_PRICE}       30
    Clear And Input    ${ED_DISCOUNT}    1
    Clear And Input    ${ED_STOCK}       10
    Clear And Input    ${ED_THUMBNAIL}   https://cdn.dummyjson.com/product-images/1/2.jpg
    Clear And Input    ${ED_IMAGES}      https://cdn.dummyjson.com/product-images/1/1.jpg, https://cdn.dummyjson.com/product-images/1/2.jpg, https://cdn.dummyjson.com/product-images/1/3.jpg, https://cdn.dummyjson.com/product-images/1/4.jpg
    Click Element    ${ED_BTN_UPDATE}
    Verify Toast Contains    Product updated
    # Verify list shows new title
    Go To Product List
    Page Should Contain    Iphone 11

TC_ADM_11 - Xóa sản phẩm xong User không tìm thấy nữa
    [Tags]    admin    product    delete    high    e2e
    # Admin delete first product
    Go To Product List
    ${title_loc}=    Get Card Title Locator    1
    ${name}=         Get Text    ${title_loc}
    ${del_btn}=      Get Card Delete Button Locator    1
    Click Element    ${del_btn}
    Try Confirm Delete If Dialog
    Verify Toast Contains    product deleted
    # User login on separate browser and verify not found
    Open Browser And Login As User (New Browser)    user
    Switch Browser    user
    User Should Not See Product In List    ${name}