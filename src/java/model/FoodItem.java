package model;

import java.math.BigDecimal;

/**
 * Model class for table: FoodItem
 * Columns: food_id, category_id, food_name, description, price, image_url, is_available
 */
public class FoodItem {

    private int foodId;            // food_id
    private int categoryId;        // category_id
    private String foodName;       // food_name
    private String description;    // description
    private BigDecimal price;      // price
    private String imageUrl;       // image_url
    private boolean isAvailable;   // is_available

    public FoodItem() {
    }

    public FoodItem(int foodId, int categoryId, String foodName, String description,
                    BigDecimal price, String imageUrl, boolean isAvailable) {
        this.foodId = foodId;
        this.categoryId = categoryId;
        this.foodName = foodName;
        this.description = description;
        this.price = price;
        this.imageUrl = imageUrl;
        this.isAvailable = isAvailable;
    }

    public int getFoodId() {
        return foodId;
    }

    public void setFoodId(int foodId) {
        this.foodId = foodId;
    }

    public int getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(int categoryId) {
        this.categoryId = categoryId;
    }

    public String getFoodName() {
        return foodName;
    }

    public void setFoodName(String foodName) {
        this.foodName = foodName;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public boolean isAvailable() {
        return isAvailable;
    }

    public void setAvailable(boolean isAvailable) {
        this.isAvailable = isAvailable;
    }

    @Override
    public String toString() {
        return "FoodItem{" +
                "foodId=" + foodId +
                ", categoryId=" + categoryId +
                ", foodName='" + foodName + '\'' +
                ", description='" + description + '\'' +
                ", price=" + price +
                ", imageUrl='" + imageUrl + '\'' +
                ", isAvailable=" + isAvailable +
                '}';
    }
}
