*** Settings ***
Documentation    Shared locators (XPath selectors) for all test suites


*** Variables ***
# ===== LOGIN PAGE ELEMENTS =====
${EMAIL_INPUT}           xpath://input[@name="email" or @type="email" or contains(@placeholder,"Email")]
${PASS_INPUT}            xpath://input[@name="password" or @type="password" or contains(@placeholder,"Pass")]
${LOGIN_BTN}             xpath://button[@type="submit" or normalize-space(.)="Login" or normalize-space(.)="Sign in"]

# ===== MESSAGE / ERROR ELEMENTS =====
${TOAST_OR_ALERT}        xpath://*[@role="alert" or @role="status" or contains(@class,"toast") or contains(@class,"snackbar") or contains(@class,"MuiAlert") or contains(@class,"Snackbar")]

# Helper text near input fields
${EMAIL_ERROR}           xpath://*[self::p or self::span or self::div][normalize-space(.)="Enter a valid email"]
${PASS_REQUIRED}         xpath://input[@name="password" or @type="password" or contains(@placeholder,"Pass")]/following::*[self::p or self::span or self::div][contains(normalize-space(.),"required")][1]
${EMAIL_REQUIRED}        xpath://input[@name="email" or @type="email" or contains(@placeholder,"Email")]/following::*[self::p or self::span or self::div][contains(normalize-space(.),"required")][1]

# ===== SUCCESS MARKERS =====
${DASHBOARD_MARKER}      xpath://*[(self::h1 or self::div) and (contains(., "Dashboard") or contains(., "Home"))]
${HEADER_AVATAR}         xpath://header//img[contains(@class,"avatar") or contains(@alt,"avatar") or contains(@src,"http")]
${ADMIN_MENU}            xpath://header//*[contains(., "Admin") or contains(., "ADMIN")] | //*[(self::a or self::button) and contains(@href,"admin")]

# ===== USER MENU & LOGOUT =====
${AVATAR_BTN}            xpath://button[@aria-label="Open settings"]
${LOGOUT_BTN}            xpath://*[(@role="menuitem" or self::li or self::button or self::a)][contains(normalize-space(.),"Logout")]

# ===== PRODUCT LIST (Cards) =====
# Base xpath for all product cards
${X_CARD_ALL}            //div[contains(@class,"MuiPaper-root") and .//h6[contains(@class,"MuiTypography-h6")]]
${X_CARD_ALL_ADMIN}      //div[contains(@class,"MuiStack-root") and @elevation and .//h6[contains(@class,"MuiTypography-h6")]]

# First card (for wait/verify)
${FIRST_CARD}            xpath:(//div[contains(@class,"MuiPaper-root") and .//h6[contains(@class,"MuiTypography-h6")]])[1]
${FIRST_CARD_TITLE}      xpath:((//div[contains(@class,"MuiPaper-root") and .//h6[contains(@class,"MuiTypography-h6")]])[1]//h6[contains(@class,"MuiTypography-h6")])[1]

# Card element templates (use with index replacement)
${X_CARD_TITLE_I}        xpath:((//div[contains(@class,"MuiPaper-root") and .//h6[contains(@class,"MuiTypography-h6")]])[INDEX]//h6[contains(@class,"MuiTypography-h6")])[1]
${X_CARD_IMG_I}          xpath:((//div[contains(@class,"MuiPaper-root") and .//h6[contains(@class,"MuiTypography-h6")]])[INDEX]//img)[1]

# Admin card templates
${X_CARD_TITLE_ADMIN_I}       xpath:((//div[contains(@class,"MuiStack-root") and @elevation and .//h6[contains(@class,"MuiTypography-h6")]])[INDEX]//h6[contains(@class,"MuiTypography-h6")])[1]
${X_CARD_UPDATE_BTN_I}        xpath:(//a[contains(@href,"/admin/product-update") and normalize-space(.)="Update"])[INDEX]
${X_CARD_DELETE_BTN_I}        xpath:(//button[normalize-space(.)="Delete" or .//*[normalize-space(.)="Delete"]])[INDEX]

# ===== PRODUCT DETAIL PAGE =====
${PD_STOCK_LABEL}        xpath://p[normalize-space(.)="In Stock" or (contains(normalize-space(.),"Only") and contains(normalize-space(.),"left"))]
${PD_BTN_ADD_TO_CART}    xpath://button[normalize-space(.)="Add To Cart" or .//*[normalize-space(.)="Add To Cart"]]
${PD_BTN_IN_CART}        xpath://button[normalize-space(.)="In cart" or normalize-space(.)="In Cart" or .//*[normalize-space(.)="In cart"] or .//*[normalize-space(.)="In Cart"]]

# ===== QUANTITY CONTROLS =====
${QTY_WRAP_BASE}         //div[.//button[normalize-space(.)="-"] and .//button[normalize-space(.)="+"] and .//p[normalize-space(.)!=""]]
${QTY_WRAP}              xpath:${QTY_WRAP_BASE}
${QTY_MINUS}             xpath:${QTY_WRAP_BASE}//button[normalize-space(.)="-"] | //button[contains(@style,"background-color") and normalize-space(.)="-"]
${QTY_PLUS}              xpath:${QTY_WRAP_BASE}//button[normalize-space(.)="+"] | //button[contains(@style,"background-color") and normalize-space(.)="+"]
${QTY_VALUE}             xpath://button[normalize-space(.)="-"]/following-sibling::p[1] | //p[preceding-sibling::button[normalize-space(.)="-"] and following-sibling::button[normalize-space(.)="+"]]

# ===== VARIANT SELECTORS =====
${VARIANT_ERR}           xpath://*[contains(normalize-space(.),"Please select option")]
${COLOR_OPTION_1}        xpath:(//*[@data-testid="color-option"] | //*[@role="button" and contains(@class,"color")])[1]
${SIZE_OPTION_1}         xpath:(//*[@data-testid="size-option"]  | //*[@role="button" and contains(@class,"size")])[1]

# ===== GALLERY CONTROLS =====
${GALLERY_IMG}           xpath://img[@alt and contains(@src,"http")]
${GALLERY_NEXT}          xpath://button[contains(., "Next")]
${GALLERY_PREV}          xpath://button[contains(., "Previous") or contains(., "Back")]

# ===== SORT DROPDOWN =====
${SORT_LABEL}            xpath://label[@id="sort-dropdown" and normalize-space(.)="Sort"]
${SORT_DROPDOWN}         xpath://div[@role="combobox" and @aria-labelledby="sort-dropdown"]
${SORT_LISTBOX}          xpath://ul[@role="listbox"]
${SORT_OPT_RESET}        xpath://li[@role="option" and (normalize-space(.)="reset" or normalize-space(.)="Reset")]
${SORT_OPT_L2H}          xpath://li[@role="option" and contains(translate(normalize-space(.),'ABCDEFGHIJKLMNOPQRSTUVWXYZ','abcdefghijklmnopqrstuvwxyz'),'low') and contains(translate(normalize-space(.),'ABCDEFGHIJKLMNOPQRSTUVWXYZ','abcdefghijklmnopqrstuvwxyz'),'high')]
${SORT_OPT_H2L}          xpath://li[@role="option" and contains(translate(normalize-space(.),'ABCDEFGHIJKLMNOPQRSTUVWXYZ','abcdefghijklmnopqrstuvwxyz'),'high') and contains(translate(normalize-space(.),'ABCDEFGHIJKLMNOPQRSTUVWXYZ','abcdefghijklmnopqrstuvwxyz'),'low')]

# ===== PAGINATION =====
${PAGINATION_ROOT}       xpath://ul[contains(@class,"MuiPagination-ul")]
${PAGE_2_BTN}            xpath://ul[contains(@class,"MuiPagination-ul")]//button[normalize-space(.)="2"]
${NEXT_BTN}              xpath://ul[contains(@class,"MuiPagination-ul")]//button[contains(@aria-label,"next") or contains(@aria-label,"Next")]
${PREV_BTN}              xpath://ul[contains(@class,"MuiPagination-ul")]//button[contains(@aria-label,"previous") or contains(@aria-label,"Previous")]

# ===== CART ELEMENTS =====
${CART_ICON_BTN}         xpath://button[.//svg[@data-testid='ShoppingCartOutlinedIcon']] | xpath://button[@type='button'][.//svg[contains(@class,'ShoppingCart')]] | xpath://svg[@data-testid='ShoppingCartOutlinedIcon']/ancestor::button | xpath://*[contains(@class,'MuiIconButton')][.//svg[@data-testid='ShoppingCartOutlinedIcon']]
${CART_ITEM_ANY}         xpath://*[@data-testid="cart-item"] | //div[contains(@class,"cart-item")] | //main//*[contains(., "Cart")]/following::*[1]
${CART_BADGE}            xpath://span[contains(@class,"MuiBadge-badge")]
${CART_ITEM_COLOR}       xpath://*[@data-testid="cart-item"]//p[contains(text(),"Color:") or contains(text(),"Colour:")]
${CART_ITEM_SIZE}        xpath://*[@data-testid="cart-item"]//p[contains(text(),"Size:")]
${CART_ITEM_QTY}         xpath://*[@data-testid="cart-item"]//*[contains(@class,"quantity") or @data-testid="cart-item-quantity"]

# ===== ADMIN EDIT PAGE =====
${ED_TITLE}              xpath://input[@name="title" or contains(@placeholder,"Title") or @id="title"]
${ED_DESC}               xpath://textarea[@name="description" or contains(@placeholder,"Description") or @id="description"] | //input[@name="description" or contains(@placeholder,"Description") or @id="description"]
${ED_PRICE}              xpath://input[@name="price" or contains(@placeholder,"Price") or @id="price"]
${ED_DISCOUNT}           xpath://input[@name="discountPercentage" or contains(@placeholder,"Discount") or @id="discountPercentage"]
${ED_STOCK}              xpath://input[@name="stockQuantity" or @name="stock" or contains(@placeholder,"Stock") or contains(@placeholder,"Quantity") or @id="stock"]
${ED_THUMBNAIL}          xpath://input[@name="thumbnail" or contains(@placeholder,"Thumbnail") or @id="thumbnail"]
${ED_IMAGES}             xpath://input[@name="image0" or starts-with(@name,"image")]
${ED_IMAGE_0}            xpath://input[@name="image0"]
${ED_IMAGE_1}            xpath://input[@name="image1"]
${ED_IMAGE_2}            xpath://input[@name="image2"]
${ED_IMAGE_3}            xpath://input[@name="image3"]
${ED_BTN_UPDATE}         xpath://*[(self::button or self::a) and (normalize-space(.)="Update" or .//*[normalize-space(.)="Update"])]
${ED_BTN_CANCEL}         xpath://*[(self::button or self::a) and (normalize-space(.)="Cancel" or .//*[normalize-space(.)="Cancel"])]

# ===== CONFIRM DELETE DIALOG =====
${DLG_CONFIRM_DELETE}    xpath://button[normalize-space(.)="Yes" or normalize-space(.)="OK" or normalize-space(.)="Confirm" or normalize-space(.)="Delete"]
